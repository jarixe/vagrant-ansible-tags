require "pathname"
require "vagrant-ansible-tags/plugin"

module VagrantPlugins
  module AnsibleTags
    def self.source_root
      @source_root ||= Pathname.new(File.expand_path("../../", __FILE__))
    end
  end
end
