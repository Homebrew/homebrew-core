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
    manifest_sha256 "e9c6b742ad07c83443ac65593b66c8dc3e49a0ef5477f0114955d89100b18145"
    sha256               arm64_golden_gate: "250c7858f3674baad04690f4d2100639ef1e85ba78b23e49a4edd233e91dcdf9"
    sha256               arm64_tahoe:       "394cd287d0969d29344d95a55b1b973b089fc102f393c72b93c6db3a7308a03c"
    sha256               arm64_sequoia:     "8797f3bec7444c742a2748bacffca18e65cbc440ffee8a024051fbe98b7124ca"
    sha256 cellar: :any, arm64_linux:       "d4c744c0003b53c3d66ff3ec408d79d124a01c33fa731f6ee64e534894117320"
    sha256 cellar: :any, x86_64_linux:      "8a786be88c05af579c8e41806b48807336686ebe4015af22b55b1e492d830583"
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
