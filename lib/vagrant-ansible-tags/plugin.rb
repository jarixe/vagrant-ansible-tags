begin
  require "vagrant"
rescue LoadError
  raise "The vagrant-ansible-tags plugin must be run within Vagrant."
end

module VagrantPlugins
  module AnsibleTags
    class Plugin < Vagrant.plugin("2")
      name "vagrant-ansible-tags"
      description <<-DESC
        Adds --tags and --skip-tags options to `vagrant provision`, allowing
        Ansible tags to be passed directly on the command line without any
        Vagrantfile changes.
      DESC

      command("provision") do
        require_relative "command/provision"
        Command::Provision
      end

      command("up") do
        require_relative "command/up"
        Command::Up
      end

      action_hook(:inject_ansible_tags, :machine_action_provision) do |hook|
        require_relative "action/inject_ansible_tags"
        hook.prepend(Action::InjectAnsibleTags)
      end

      action_hook(:inject_ansible_tags_on_up, :machine_action_up) do |hook|
        require_relative "action/inject_ansible_tags"
        hook.prepend(Action::InjectAnsibleTags)
      end
    end
  end
end
