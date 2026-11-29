class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.11.15.tar.gz"
  sha256 "7e390c9be39da45923028fea59a96803c87e00e5d2a0b4b5ce9c82dd85c054bf"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f9907c52651381b4acd1685777e6b7c250bb47ec4b93932a331a780095599c34"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ce3d9e62648df99cb2fcb74b274ad3b6c5089fbe0fb870d5604de8180bcad88"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac5f9b052f96d52e29f9f88b923b768e0a1a70e86cf0224323c0ab757f89a520"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5d0c0f5d6a20fffe6af6f75c57eb5a605f3dfe91a981598a4f7b173c581d05c"
    sha256 cellar: :any,                 arm64_linux:       "09b11a3797db24447ebc45bc4805cd4128c5410fb563c7d5362cb32c9e353699"
    sha256 cellar: :any,                 x86_64_linux:      "dc5e766d26849067e856468ea39eefc77a2f906c5a3d668a65b0054066e9c76b"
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
