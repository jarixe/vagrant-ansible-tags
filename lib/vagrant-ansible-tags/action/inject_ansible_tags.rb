module VagrantPlugins
  module AnsibleTags
    module Action
      class InjectAnsibleTags
        def initialize(app, env)
          @app = app
        end

        def call(env)
          tags      = ENV['VAGRANT_ANSIBLE_TAGS']
          skip_tags = ENV['VAGRANT_ANSIBLE_SKIP_TAGS']

          if tags || skip_tags
            env[:machine].config.vm.provisioners.each do |provisioner|
              next unless [:ansible, :ansible_local].include?(provisioner.type)

              provisioner.config.tags      = tags.split(',').map(&:strip)      if tags
              provisioner.config.skip_tags = skip_tags.split(',').map(&:strip) if skip_tags
            end
          end

          @app.call(env)
        end
      end
    end
  end
end
