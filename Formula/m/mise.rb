class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.12.tar.gz"
  sha256 "7ed432dfd7b95e2b0e99168c6d505c5f42f3ce262cc11e5838c5acff4b3f8b12"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "18e87db498d1d24e9f7d7b2adbd53b5f131a77393d26dd2ce361d8991bcf0bbc"
    sha256               arm64_golden_gate: "e10a858deea402f78de533060c20bd22fd2f9a6d7b628acb042f38f72788573e"
    sha256               arm64_tahoe:       "aecd03d54ebf52c2797da4e69190cfcdab67f259ea6d19c6cf038c6658644c71"
    sha256               arm64_sequoia:     "27109017a0f5f9883d280867c24a9e5518f8bc9bc2491664361a9eb18f469579"
    sha256 cellar: :any, arm64_linux:       "7dda5eb59687e8a3516ce876b1f0bc66886adb3d794a458ae862bdd6df2988a3"
    sha256 cellar: :any, x86_64_linux:      "11d67f70fc96f701f88813f1cdfa4ce90e57c5af85c05ac4a059d95badfe8036"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
  end

  # downloads crates during install and binaries in the test
  deny_network_access! :postinstall

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args
    man1.install "man/man1/mise.1"
    lib.mkpath
    touch lib/".disable-self-update"
    (share/"fish/vendor_conf.d/mise-activate.fish").write <<~FISH
      if [ "$MISE_FISH_AUTO_ACTIVATE" != "0" ]
        #{opt_bin}/mise activate fish | source
      end
    FISH

    # Untrusted config path problem, `generate_completions_from_executable` is not usable
    bash_completion.install "completions/mise.bash" => "mise"
    fish_completion.install "completions/mise.fish"
    zsh_completion.install "completions/_mise"
  end

  def caveats
    <<~EOS
      If you are using fish shell, mise will be activated for you automatically.
    EOS
  end

  test do
    system bin/"mise", "settings", "set", "experimental", "true"
    system bin/"mise", "use", "go@1.23"
    assert_match "1.23", shell_output("#{bin}/mise exec -- go version")
  end
end
