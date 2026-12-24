# Contributing to DevHive

Thank you for your interest. Bug reports, fixes and documentation improvements are welcome. You can write in English or French.

## Reporting a problem

Open an issue and include:

- your host operating system, and your Vagrant and VirtualBox versions;
- the virtual machine concerned;
- the command you ran and the relevant output. Remove any password or token first.

## Proposing a change

1. Fork the repository and create a branch from `main`.
2. Keep each pull request focused on one topic.
3. Run the checks below.
4. Open the pull request and describe what you changed and what you tested.

```sh
vagrant validate
bash -n script_install/*.sh
```

A syntax check is not enough for a change to an Ansible role or an installation script. Provision the machine concerned, for example `vagrant up DevC`, and say which machines you tested.

## Documentation

The documentation exists in French, English, German and Spanish. If you can update only some of the languages, say so in the pull request.

## Security

Never commit passwords, keys or tokens.

## Licence

By contributing, you agree that your contribution is published under the [MIT licence](LICENSE).
