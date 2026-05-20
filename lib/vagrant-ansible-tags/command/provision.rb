require 'optparse'

module VagrantPlugins
  module AnsibleTags
    module Command
      class Provision < Vagrant.plugin("2", :command)
        def self.synopsis
          "provisions the vagrant machine"
        end

        def execute
          options = {}
          options[:provision_types] = nil

          opts = OptionParser.new do |o|
            o.banner = "Usage: vagrant provision [vm-name] [--provision-with x,y,z] [--tags x,y,z] [--skip-tags x,y,z]"

            o.on("--provision-with x,y,z", Array,
                 "Enable only certain provisioners, by type or by name.") do |list|
              options[:provision_types] = list.map { |type| type.to_sym }
            end

            o.on("--tags x,y,z", String,
                 "Only run Ansible plays and tasks tagged with these values.") do |tags|
              ENV['VAGRANT_ANSIBLE_TAGS'] = tags
            end

            o.on("--skip-tags x,y,z", String,
                 "Only run Ansible plays and tasks whose tags do not match these values.") do |skip_tags|
              ENV['VAGRANT_ANSIBLE_SKIP_TAGS'] = skip_tags
            end
          end

          argv = parse_options(opts)
          return if !argv

          @logger.debug("'provision' each target VM...")
          with_target_vms(argv) do |machine|
            machine.action(:provision, options)
          end

          0
        end
      end
    end
  end
end
