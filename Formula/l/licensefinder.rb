class Licensefinder < Formula
  desc "Find licenses for your project's dependencies"
  homepage "https://github.com/sparklemotion/license_finder"
  url "https://rubygems.org/downloads/license_finder-7.2.3.gem"
  sha256 "93e56f5cc1e2fbb2eb6da8d70415f706b580854ecf065a0f46f7f88b71de7c93"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "97e73ac911a1648e86be9c63674e3410c9cb18b512906dabb3175c6c9c0ea239"
    sha256 cellar: :any, arm64_golden_gate: "dc83a0231473d7ae7841e320dddf37609e3c843643ef04c349cdb74a6975d4c5"
    sha256 cellar: :any, arm64_tahoe:       "ab9bb89d42796ef6ac405933274e73bed8f8e40c911139beb6dadf2409a06feb"
    sha256 cellar: :any, arm64_sequoia:     "a1ad1231441e41703d9aa34d3202878b24847193afe0bd8cda70fe57e353292a"
    sha256 cellar: :any, arm64_linux:       "47e02d4a403f26c0187205dee41ed1e04135c2d5bedb97222a48289cb33a8379"
    sha256 cellar: :any, x86_64_linux:      "8f9c85c384816ea8cbbde1489d0f4e5db1e9110f6a8822043097e2fbc7ef34bd"
  end

  depends_on "ruby"

  # List with `gem install --cooldown 1 --explain license_finder -v #{version}`
  resource "bundler" do
    url "https://rubygems.org/downloads/bundler-4.1.0.gem"
    sha256 "d7b7a797b988e544a0677a9c6ed78146f2f63d05ae1af8bc7d9426cf88b46377"
  end

  resource "csv" do
    url "https://rubygems.org/downloads/csv-3.3.5.gem"
    sha256 "6e5134ac3383ef728b7f02725d9872934f523cb40b961479f69cf3afa6c8e73f"
  end

  resource "logger" do
    url "https://rubygems.org/downloads/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  resource "racc" do
    url "https://rubygems.org/downloads/racc-1.8.1.gem"
    sha256 "4a7f6929691dbec8b5209a0b373bc2614882b55fc5d2e447a21aaa691303d62f"
  end

  resource "rexml" do
    url "https://rubygems.org/downloads/rexml-3.4.4.gem"
    sha256 "19e0a2c3425dfbf2d4fc1189747bdb2f849b6c5e74180401b15734bc97b5d142"
  end

  resource "rubyzip" do
    url "https://rubygems.org/downloads/rubyzip-3.7.1.gem"
    sha256 "483aa0f698822a290c0edf2aee6f41bc80870878cb5cd74af03b48d006c85e9e"
  end

  resource "thor" do
    url "https://rubygems.org/downloads/thor-1.5.0.gem"
    sha256 "e3a9e55fe857e44859ce104a84675ab6e8cd59c650a49106a05f55f136425e73"
  end

  resource "tomlrb" do
    url "https://rubygems.org/downloads/tomlrb-2.0.5.gem"
    sha256 "6e9a5e70a94a723842e770fcd14c49867703500d07cd03ebb6c343138a7b4477"
  end

  resource "with_env" do
    url "https://rubygems.org/downloads/with_env-1.1.0.gem"
    sha256 "50b3e4f0a6cda8f90d8a6bd87a6261f6c381429abafb161c4c69ad4a0cd0b6e4"
  end

  resource "xml-simple" do
    url "https://rubygems.org/downloads/xml-simple-1.1.9.gem"
    sha256 "d21131e519c86f1a5bc2b6d2d57d46e6998e47f18ed249b25cad86433dbd695d"
  end

  allow_network_access! :test

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies", "--no-document", "--install-dir", libexec
    end
    system "gem", "install", "--ignore-dependencies", "license_finder-#{version}.gem"

    bin.install libexec/"bin/license_finder"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    ENV["GEM_PATH"] = ENV["GEM_HOME"] = testpath
    ENV.prepend_path "PATH", formula_opt_bin("ruby")

    (testpath/"Gemfile").write <<~RUBY
      source 'https://rubygems.org'
      gem 'license_finder', '#{version}'
      gem 'racc'
    RUBY

    system "bundle", "install"
    assert_match "license_finder, #{version}, #{license}",
                  shell_output(bin/"license_finder", 1)
  end
end
