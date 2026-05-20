# coding: utf-8
lib = File.expand_path('../lib', __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'vagrant-ansible-tags/version'

Gem::Specification.new do |spec|
  spec.name          = "vagrant-ansible-tags"
  spec.version       = VagrantPlugins::AnsibleTags::VERSION
  spec.authors       = ["Jari Engelbarts"]
  spec.email         = ["github@jariengelbarts.com"]

  spec.summary       = "Adds --tags and --skip-tags to vagrant provision for Ansible"
  spec.description   = <<-DESC
    A Vagrant plugin that adds --tags and --skip-tags options to the
    vagrant provision command, allowing Ansible tags to be passed directly
    on the command line without any Vagrantfile changes.
  DESC
  spec.homepage      = "https://github.com/jarixe/vagrant-ansible-tags"
  spec.license       = "MIT"

  spec.files         = Dir["lib/**/*.rb", "*.gemspec", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]
end
