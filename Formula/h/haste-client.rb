class HasteClient < Formula
  desc "CLI client for haste-server"
  homepage "https://hastebin.com/"
  url "https://github.com/toptal/haste-client/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "9f7e943be47408ba0b9765328794e7b87bdb2a785f1e9edb5d541d67b4a75d31"
  license "MIT"
  revision 2
  head "https://github.com/toptal/haste-client.git", branch: "master"

  bottle do
    manifest_sha256 "5aad2f501c4b95000a8e43df6fa5db51c703a5c2eb0f75b1b2efeb4a02f03d6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "896ee31e42cbb6469b782f0501ff16cad0e536d9e50fcc4f603c15af19c9397a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e6968438749dec734a5a5ab8c4dac48fd5eee5b2c8adfe6ec8908d17c72788c1"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:  "e6968438749dec734a5a5ab8c4dac48fd5eee5b2c8adfe6ec8908d17c72788c1"
    sha256 cellar: :any_skip_relocation, arm64_ventura: "e6968438749dec734a5a5ab8c4dac48fd5eee5b2c8adfe6ec8908d17c72788c1"
    sha256 cellar: :any_skip_relocation, sonoma:        "e6968438749dec734a5a5ab8c4dac48fd5eee5b2c8adfe6ec8908d17c72788c1"
    sha256 cellar: :any_skip_relocation, ventura:       "e6968438749dec734a5a5ab8c4dac48fd5eee5b2c8adfe6ec8908d17c72788c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d3a5464d1d5022277c0c64052cc9bc98d2664901f78ad655e153fea1fcb08c44"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "dee9ebcf14e0273c14d8e28ceb77984f9fcd521e11cbc65f74762897d0e73cba"
  end

  deprecate! date: "2025-04-18", because: :repo_archived
  disable! date: "2026-04-18", because: :repo_archived

  uses_from_macos "ruby"

  resource "faraday" do
    url "https://rubygems.org/gems/faraday-0.17.6.gem"
    sha256 "a572118695fce2937e3a8bed33498ac0c25a263cdb570ea5cd2e41b36c821c34"
  end

  resource "json" do
    on_linux do
      url "https://rubygems.org/gems/json-2.6.3.gem"
      sha256 "86aaea16adf346a2b22743d88f8dcceeb1038843989ab93cda44b5176c845459"
    end
  end

  resource "multipart-post" do
    url "https://rubygems.org/gems/multipart-post-2.3.0.gem"
    sha256 "3dcdd74a767302559fcf91a63b568ee00770494ce24195167b1c147ab3f6fe51"
  end

  allow_network_access! [:build, :test]

  def install
    ENV["GEM_HOME"] = libexec
    resources.each do |r|
      system "gem", "install", r.cached_download, "--no-document",
             "--install-dir", libexec
    end
    system "gem", "build", "haste.gemspec"
    system "gem", "install", "--ignore-dependencies", "haste-#{version}.gem"
    bin.install libexec/"bin/haste"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    test_file = testpath/"dummy_file"
    touch test_file
    output = shell_output("#{bin}/haste #{test_file} 2>&1", 1)
    assert_match "Unauthorized request: missing access token", output
  end
end
