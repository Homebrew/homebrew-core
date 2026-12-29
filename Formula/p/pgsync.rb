class Pgsync < Formula
  desc "Sync Postgres data between databases"
  homepage "https://github.com/ankane/pgsync"
  url "https://github.com/ankane/pgsync/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "485c38e4c5bfec943bf8781f8c8ca4b773011c5767fb30be44d373566f40d5dc"
  license "MIT"
  revision 2

  bottle do
    manifest_sha256 "6d71a5e4cfd5839099796d0b0c113a3e20bbfd943c08211c75efc16d23097b14"
    sha256 cellar: :any, arm64_golden_gate: "b918ba0026ca0cec7d68391ff0f5e42d7235243ee650d261f0a4ee3310fd07cd"
    sha256 cellar: :any, arm64_tahoe:       "77ef0518a56ecc56ffbdc0967e5d2a87c248ec75f5447beccf2bb3ac312a2719"
    sha256 cellar: :any, arm64_sequoia:     "1a1b459b6a5845261766f93b8fb5fcac0a999e1fbbeefb72f4fa65f8247c69b1"
    sha256 cellar: :any, arm64_linux:       "b6d383f1ab5e1f9f1f3d988159e241f8e52e8acafa0b03937bf4662089d12c04"
    sha256 cellar: :any, x86_64_linux:      "c64aa9e84a9a7ed01e19915490a600ab17dc7a315cbc5d75093b10cfa9f36dca"
  end

  depends_on "libpq"
  depends_on "ruby"

  resource "parallel" do
    url "https://rubygems.org/gems/parallel-1.27.0.gem"
    sha256 "4ac151e1806b755fb4e2dc2332cbf0e54f2e24ba821ff2d3dcf86bf6dc4ae130"
  end

  resource "pg" do
    url "https://rubygems.org/gems/pg-1.6.2.gem"
    sha256 "58614afd405cc9c2c9e15bffe8432e0d6cfc58b722344ad4a47c73a85189c875"
  end

  resource "slop" do
    url "https://rubygems.org/gems/slop-4.10.1.gem"
    sha256 "844322b5ffcf17ed4815fdb173b04a20dd82b4fd93e3744c88c8fafea696d9c7"
  end

  resource "tty-cursor" do
    url "https://rubygems.org/gems/tty-cursor-0.7.1.gem"
    sha256 "79534185e6a777888d88628b14b6a1fdf5154a603f285f80b1753e1908e0bf48"
  end

  resource "tty-spinner" do
    url "https://rubygems.org/gems/tty-spinner-0.9.3.gem"
    sha256 "0e036f047b4ffb61f2aa45f5a770ec00b4d04130531558a94bfc5b192b570542"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec
    ENV["PG_CONFIG"] = formula_opt_bin("libpq")/"pg_config"

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end

    system "gem", "build", "pgsync.gemspec"
    system "gem", "install", "--ignore-dependencies", "pgsync-#{version}.gem"

    bin.install libexec/"bin/pgsync"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    system bin/"pgsync", "--init"
    assert_path_exists testpath/".pgsync.yml"
  end
end
