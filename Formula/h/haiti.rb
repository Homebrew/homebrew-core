class Haiti < Formula
  desc "Hash type identifier"
  homepage "https://noraj.github.io/haiti/#/"
  url "https://github.com/noraj/haiti/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "505ae91562ad8c21e31874b77c0000fc8bf649aaf031a05b15aaa92124f2ddf2"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "6952c79b923782ac865663e38e636756bc4e16d88438793277a3e18e2dc8c845"
    sha256 cellar: :any, arm64_golden_gate: "924f02c77fa9b21f14399b57ec4945b3e7afac379633fdfe4dd1694976f241cf"
    sha256 cellar: :any, arm64_tahoe:       "992bf0dd4248e0bd7f3e2fe4425fe9bc50392c9bf12acdf66f6e764f0c906968"
    sha256 cellar: :any, arm64_sequoia:     "1b859ca1df468b813010763d3a082e7d229855139c95610c2fe9ea0083e2373a"
    sha256 cellar: :any, arm64_linux:       "adf44a71f8234ad28247c4783a7e4befd40b50b00ca776124d3282b0a6f66a85"
    sha256 cellar: :any, x86_64_linux:      "b300f153a49d1cbcec5807d3631d33b7efe6ffb638c612007542d6aaa52c0043"
  end

  depends_on "rust" => :build # for commonmarker
  depends_on "ruby@4.0" # commonmarker 2.10.0 does not build with Ruby 4.1

  uses_from_macos "llvm" # for libclang

  # Backport dependency update commits to fix build after removal of yard fork.
  # The diff is the Gemfile updates in following range (other changes are docs/dev):
  # https://github.com/noraj/haiti/compare/v4.0.0...8dd7b467b5387f8022bf33d01c7e719a6afb45b0
  patch do
    file "Patches/haiti/4.0.0.diff"
    type :backport
  end

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    system "bundle", "cache", "--no-install"

    commonmarker = buildpath.glob("vendor/cache/commonmarker-*.gem").first
    mktemp do
      system "gem", "unpack", commonmarker
      system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", commonmarker.basename(".gem")/"Cargo.toml"
    end
  end

  def install
    ENV["GEM_HOME"] = libexec
    ENV["RB_SYS_FORCE_INSTALL_RUST_TOOLCHAIN"] = "false" # Avoid installing rustup

    # commonmarker fails to build with parallel jobs
    ENV.deparallelize { system "bundle", "install", "--local" }
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-hash-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_match version.to_s, shell_output("#{bin}/haiti --version")

    output = shell_output("#{bin}/haiti 12c87370d1b5472793e67682596b60efe2c6038d63d04134a1a88544509737b4")
    assert_match "[JtR: raw-sha256]", output
  end
end
