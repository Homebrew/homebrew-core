class Dory < Formula
  desc "Development proxy for docker"
  homepage "https://github.com/freedomben/dory"
  url "https://github.com/FreedomBen/dory/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "8c385d898aed2de82f7d0ab5c776561ffe801dd4b222a07e25e5837953355b81"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "03de98c136ad645ac274fe1de8993f2c454c22a300786f182abd171c27a2c804"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "087d59ccfd54add1f7f051a96d1281b98a357941e91b0dcac694d38966feb329"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "087d59ccfd54add1f7f051a96d1281b98a357941e91b0dcac694d38966feb329"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "087d59ccfd54add1f7f051a96d1281b98a357941e91b0dcac694d38966feb329"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a7a885b2e95cc9c103a2aec55479ba9322ada167bd3718b38971a0d34f5bb4d2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a7a885b2e95cc9c103a2aec55479ba9322ada167bd3718b38971a0d34f5bb4d2"
  end

  depends_on "ruby"

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    shell_output(bin/"dory")

    system bin/"dory", "config-file"
    assert_path_exists testpath/".dory.yml", "Dory could not generate config file"

    version = shell_output("#{bin}/dory version")
    assert_match version.to_s, version, "Unexpected output of version"
  end
end
