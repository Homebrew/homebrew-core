class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.1.tar.gz"
  sha256 "9b45cf5740b4e9d50581cd4eebbb43273ce54942e699ecedf88370fb59a8c506"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c86d7e8cef99f36835e514452fe4dbd915a0aeee9e3c418b8bfc99ab6874a4e9"
    sha256               arm64_golden_gate: "20a93ae8327e483dd15aab787d4f30df2fc45d671d18ff3874ff3d6b4f2f152f"
    sha256               arm64_tahoe:       "03874f56e7471bacbcf1ed0ac2e00435fbc85385830296564ea3fb7fcc8d5ca0"
    sha256               arm64_sequoia:     "b970a64a6ee02b921f15cbfa787d27bde0c78b6dc5693a122464a63248a6d535"
    sha256 cellar: :any, arm64_linux:       "958ce3873ff2116996d80c5b664194e6c12f53fbbf16f8d9d1579f5f2eaa9d36"
    sha256 cellar: :any, x86_64_linux:      "e12c5c11580c91d62b426beeb720c2459b63dfc7a9f4345df0b654046f5b9436"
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
