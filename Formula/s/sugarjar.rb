class Sugarjar < Formula
  desc "Helper utility for a better Git/GitHub experience"
  homepage "https://github.com/jaymzh/sugarjar/"
  url "https://github.com/jaymzh/sugarjar/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "1b698e12a0dc641046669ca87ca71c80fd96520c4cb6d350287a0d44df0df86d"
  license "Apache-2.0"
  revision 1

  bottle do
    manifest_sha256 "fe8cce0c892811a7f7ce0e79ea8a6707ae079a5bdcfb3b20e7dc98619824888a"
    sha256 cellar: :any, arm64_golden_gate: "a47cb296c7e01b41b1d3484cf55f48f9a27f895cc61236b32822680c20445763"
    sha256 cellar: :any, arm64_tahoe:       "277a9dab989341be1dda3af2ddd25e264ca6260e6e9e8c981250b2ca7ef15d66"
    sha256 cellar: :any, arm64_sequoia:     "1e128cde7900f731cb8059811c3f05a3ecca2c00c7e12efcfc3f049eafa78554"
    sha256 cellar: :any, arm64_linux:       "b90dd0980be6d3a0fed9e9bebbb542691971f94082e1a53c45d07504a693904f"
    sha256 cellar: :any, x86_64_linux:      "953ed36c5bd425f354b12b8e7582600f6ec67c875889fa041232617c7664407d"
  end

  depends_on "gh"
  depends_on "glab"
  depends_on "ruby"

  uses_from_macos "libffi"

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    system "bundle", "config", "set", "cache_all", "false"
    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/sj"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
    bash_completion.install "extras/sugarjar_completion.bash" => "sj"

    # Remove mkmf.log files to avoid shims references
    rm libexec.glob("extensions/*/*/*/mkmf.log")
  end

  test do
    output = shell_output("#{bin}/sj lint", 1)
    assert_match "sugarjar must be run from inside a git repo", output
    output = shell_output("#{bin}/sj bclean", 1)
    assert_match "sugarjar must be run from inside a git repo", output
  end
end
