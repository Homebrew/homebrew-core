class Haiti < Formula
  desc "Hash type identifier"
  homepage "https://noraj.github.io/haiti/#/"
  url "https://github.com/noraj/haiti/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "505ae91562ad8c21e31874b77c0000fc8bf649aaf031a05b15aaa92124f2ddf2"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "6ee977adffbe6e3e5915bd93d16c6177d6cb7082fae7d013c1e6159a4c0a0c69"
    sha256 cellar: :any,                 arm64_golden_gate: "9068f1f94723a6bb1ff4e9731db0554a6c219329948b0167ac136303418afec5"
    sha256 cellar: :any,                 arm64_tahoe:       "ef09a5e3923e7e0ba00693183a5668851a36f8e47e768f13a5180132800568c9"
    sha256 cellar: :any,                 arm64_sequoia:     "c09ce65d5cd612629fe4ff0b7649fc42a72c0ac3d3b1e4a2941581a068d04551"
    sha256 cellar: :any,                 arm64_sonoma:      "fae6b77a4120e87608d8f8b348b911909f6add74b33de49c5f0588e65579597d"
    sha256 cellar: :any,                 sonoma:            "2da2d09fcb8c96f0c3d84a39a8fc828203e78f7481ae0d5b13ef6092fa90ffba"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "067e1f33aede4a03ec15b5eed62e99079e842deca55926c36671efd0286c11fc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ca7559ce9ec6e944ce9516dfc68d0c9b19d01ad85b10604df164080ab280ba9a"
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
