require 'optparse'
require 'set'

module VagrantPlugins
  module AnsibleTags
    module Command
      class Up < Vagrant.plugin("2", :command)
        def self.synopsis
          "starts and provisions the vagrant environment"
        end

        def execute
          options = {}
          options[:destroy_on_error]          = true
          options[:install_provider]          = true
          options[:parallel]                  = true
          options[:provision_ignore_sentinel] = false
          options[:provision_types]           = nil

          opts = OptionParser.new do |o|
            o.banner = "Usage: vagrant up [options] [name|id]"
            o.separator ""
            o.separator "Options:"
            o.separator ""

            o.on("--[no-]provision", "Enable or disable provisioning") do |p|
              options[:provision_enabled]          = p
              options[:provision_ignore_sentinel]  = true
            end

            o.on("--provision-with x,y,z", Array,
                 "Enable only certain provisioners, by type or by name.") do |list|
              options[:provision_types]            = list.map { |type| type.to_sym }
              options[:provision_enabled]          = true
              options[:provision_ignore_sentinel]  = true
            end

            o.on("--[no-]destroy-on-error",
                 "Destroy machine if any fatal error happens (default to true)") do |destroy|
              options[:destroy_on_error] = destroy
            end

            o.on("--[no-]parallel",
                 "Enable or disable parallelism if provider supports it") do |parallel|
              options[:parallel] = parallel
            end

            o.on("--provider PROVIDER", String,
                 "Back the machine with a specific provider") do |provider|
              options[:provider] = provider
            end

            o.on("--[no-]install-provider",
                 "If possible, install the provider if it isn't installed") do |p|
              options[:install_provider] = p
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

          validate_provisioner_flags!(options, argv)

          @logger.debug("'Up' each target VM...")

          names = argv
          if names.empty?
            autostart = false
            @env.vagrantfile.machine_names_and_options.each do |n, o|
              autostart = true if o.key?(:autostart)
              o[:autostart] = true if !o.key?(:autostart)
              names << n.to_s if o[:autostart]
            end
            names = nil if autostart && names.empty?
          end

          machines = []
          if names
            machine_names = []
            with_target_vms(names, provider: options[:provider]) { |m| machine_names << m.name }
            options[:install_provider] = false if !(machine_names - names).empty?

            if options[:install_provider]
              install_providers(names, provider: options[:provider])
            end

            @env.batch(options[:parallel]) do |batch|
              with_target_vms(names, provider: options[:provider]) do |machine|
                @env.ui.info(I18n.t(
                  "vagrant.commands.up.upping",
                  name: machine.name,
                  provider: machine.provider_name))

                machines << machine
                batch.action(machine, :up, options)
              end
            end
          end

          if machines.empty?
            @env.ui.info(I18n.t("vagrant.up_no_machines"))
            return 0
          end

          machines.each do |m|
            next if !m.config.vm.post_up_message || m.config.vm.post_up_message == ""
            @env.ui.info("", prefix: false)
            m.ui.success(I18n.t(
              "vagrant.post_up_message",
              name: m.name.to_s,
              message: m.config.vm.post_up_message))
          end

          0
        end

        protected

        def install_providers(names, provider: nil)
          providers = Set.new
          with_target_vms(names, provider: provider) do |machine|
            entry = @env.machine_index.get(machine.name.to_s)
            p = provider
            p = entry.provider.to_sym if !p && entry
            p = @env.default_provider(machine: machine.name.to_sym, check_usable: false) if !p
            providers.add(p)
          end

          providers.delete_if { |name| !@env.can_install_provider?(name) }

          providers.each do |name|
            parts = Vagrant.plugin("2").manager.providers[name]
            next if !parts
            cls = parts[0]
            next if cls.installed?
            ui = Vagrant::UI::Prefixed.new(@env.ui, "")
            ui.output(I18n.t("vagrant.installing_provider", provider: name.to_s))
            ui.detail(I18n.t("vagrant.installing_provider_detail"))
            @env.install_provider(name)
          end
        end

        def validate_provisioner_flags!(options, argv)
          return if options[:provision_types].nil?

          provisioner_names = Set.new
          with_target_vms(argv) do |machine|
            machine.config.vm.provisioners.map(&:name).each do |name|
              provisioner_names.add(name)
            end
          end

          if (provisioner_names & options[:provision_types]).empty?
            (options[:provision_types] || []).each do |type|
              klass = Vagrant.plugin("2").manager.provisioners[type]
              if !klass
                raise Vagrant::Errors::ProvisionerFlagInvalid, name: type.to_s
              end
            end
          end
        end
      end
    end
  end
end
