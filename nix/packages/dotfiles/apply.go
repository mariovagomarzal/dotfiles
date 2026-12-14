package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"syscall"

	"github.com/spf13/cobra"
)

// A manager is the tool that applies a machine's configuration.
type manager struct {
	name    string
	command string
	// root is whether applying changes the system, and so runs as root.
	root bool
	// target names what the optional argument chooses, and the file under each host that defines one.
	target, file string
}

var (
	darwinManager = manager{name: "nix-darwin", command: "darwin-rebuild", root: true, target: "host", file: "darwin-configuration.nix"}
	nixosManager  = manager{name: "NixOS", command: "nixos-rebuild", root: true, target: "host", file: "configuration.nix"}
	homeManager   = manager{name: "home-manager", command: "home-manager", target: "user@host"}
)

func newApplyCmd(use string, m manager) *cobra.Command {
	var noSudo bool
	cmd := &cobra.Command{
		Use:   use + " [" + m.target + "]",
		Short: "Apply this machine's configuration with " + m.name,
		Long: "Apply a configuration from the repository with " + m.name + ", wherever the command is run.\n" +
			"With no argument, " + m.command + " chooses the configuration named after this machine.",
		Args: cobra.MaximumNArgs(1),
		RunE: func(_ *cobra.Command, args []string) error {
			return apply(m, args, !noSudo)
		},
		ValidArgsFunction: func(_ *cobra.Command, args []string, _ string) ([]string, cobra.ShellCompDirective) {
			if len(args) > 0 {
				return nil, cobra.ShellCompDirectiveNoFileComp
			}
			return targets(m), cobra.ShellCompDirectiveNoFileComp
		},
	}
	if m.root {
		cmd.Flags().BoolVar(&noSudo, "no-sudo", false, "run without sudo, such as when already root")
	}
	return cmd
}

// managers are the tools `switch` can apply a machine with, by the name of the command that runs each one.
var managers = map[string]manager{"darwin": darwinManager, "nixos": nixosManager, "home": homeManager}

// The switch command applies the machine with whichever tool manages it, so the same command works on every machine.
func newSwitchCmd() *cobra.Command {
	var noSudo bool
	var with string
	cmd := &cobra.Command{
		Use:   "switch [target]",
		Short: "Apply this machine's configuration",
		Long: "Apply a configuration from the repository with the tool that manages this machine. The tool is the one\n" +
			"given with --manager, or else `switch.manager` in the configuration file or $DOTFILES_SWITCH_MANAGER, or else\n" +
			"the one the machine runs: nix-darwin on macOS, NixOS on NixOS, and home-manager anywhere else. The target is\n" +
			"a host, or user@host for home-manager.",
		Example: `  dotfiles switch
  dotfiles switch --manager home`,
		Args: cobra.MaximumNArgs(1),
		RunE: func(_ *cobra.Command, args []string) error {
			m, err := chosen(with)
			if err != nil {
				return err
			}
			return apply(m, args, !noSudo)
		},
		ValidArgsFunction: func(_ *cobra.Command, args []string, _ string) ([]string, cobra.ShellCompDirective) {
			if len(args) > 0 {
				return nil, cobra.ShellCompDirectiveNoFileComp
			}
			m, err := chosen(with)
			if err != nil {
				return nil, cobra.ShellCompDirectiveNoFileComp
			}
			return targets(m), cobra.ShellCompDirectiveNoFileComp
		},
	}
	cmd.Flags().BoolVar(&noSudo, "no-sudo", false, "run without sudo, such as when already root")
	cmd.Flags().StringVar(&with, "manager", "", "tool to apply with: darwin, nixos or home (default from the configuration, or the machine's)")
	cmd.RegisterFlagCompletionFunc("manager", func(*cobra.Command, []string, string) ([]string, cobra.ShellCompDirective) {
		return []string{"darwin", "nixos", "home"}, cobra.ShellCompDirectiveNoFileComp
	})
	return cmd
}

// chosen is the manager named by the flag, or else by the configuration, or else the one this machine runs.
func chosen(flag string) (manager, error) {
	name := flag
	if name == "" {
		cfg, err := loadConfig()
		if err != nil {
			return manager{}, err
		}
		name = cfg.Switch.Manager
	}
	if name == "" {
		return current(), nil
	}
	m, ok := managers[name]
	if !ok {
		return manager{}, fmt.Errorf("unknown manager %q: use darwin, nixos or home", name)
	}
	return m, nil
}

// current finds the tool that manages this machine.
func current() manager {
	if _, err := os.Stat("/etc/NIXOS"); err == nil {
		return nixosManager
	}
	if _, err := exec.LookPath(darwinManager.command); err == nil && runtime.GOOS == "darwin" {
		return darwinManager
	}
	return homeManager
}

// apply replaces this process with the manager, from the repository, so sudo and the build talk to the terminal.
func apply(m manager, args []string, sudo bool) error {
	repo, err := repoPath()
	if err != nil {
		return err
	}
	bin, err := exec.LookPath(m.command)
	if err != nil {
		return fmt.Errorf("cannot find %s: is this machine managed by %s?", m.command, m.name)
	}

	flake := repo
	if len(args) > 0 {
		flake += "#" + args[0]
	}
	argv := []string{bin, "switch", "--flake", flake}
	if m.root && sudo {
		sudoBin, err := exec.LookPath("sudo")
		if err != nil {
			return errors.New("cannot find sudo: use --no-sudo when already root")
		}
		argv = append([]string{sudoBin}, argv...)
	}

	warnUntracked(repo)
	announce("Applying with "+m.name+" from", tildify(repo))
	if err := os.Chdir(repo); err != nil {
		return err
	}
	return syscall.Exec(argv[0], argv, os.Environ())
}

// warnUntracked lists the files git does not track, since a flake in a git repository cannot see them.
func warnUntracked(repo string) {
	out, err := exec.Command("git", "-C", repo, "ls-files", "--others", "--exclude-standard").Output()
	if err != nil {
		return
	}
	files := strings.Fields(string(out))
	if len(files) == 0 {
		return
	}
	announce("Not seen by Nix until added to git:", strings.Join(files, " "))
}

// targets lists the configurations a manager can apply, from the hosts directory, for completion.
func targets(m manager) []string {
	repo, err := repoPath()
	if err != nil {
		return nil
	}
	hosts, _ := filepath.Glob(filepath.Join(repo, "nix", "hosts", "*"))
	var out []string
	for _, host := range hosts {
		name := filepath.Base(host)
		if m.target == "host" {
			if _, err := os.Stat(filepath.Join(host, m.file)); err == nil {
				out = append(out, name)
			}
			continue
		}
		// A user is either `users/<user>.nix` or a `users/<user>/` directory.
		users, _ := filepath.Glob(filepath.Join(host, "users", "*"))
		for _, user := range users {
			out = append(out, strings.TrimSuffix(filepath.Base(user), ".nix")+"@"+name)
		}
	}
	return out
}
