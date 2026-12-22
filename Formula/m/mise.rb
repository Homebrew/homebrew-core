class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.15.tar.gz"
  sha256 "1296a2f49d9c621df1868aa7ab176d8b71cecbce1e6d2ff149dade51bc9b843d"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a5e5787fc35aa2f39f14d635275dfe5fcfaaefcc7488ac7ecc997cf9a860f6db"
    sha256               arm64_golden_gate: "17218527c1ceb2684d3be2c8793ea33d190c6f8cf35ea2580097d4614c527267"
    sha256               arm64_tahoe:       "e7a8c1fccbc036c1488edc21c7e725e0d9b5b58a09dd06637d0f97c4301f7de6"
    sha256               arm64_sequoia:     "4eaf9f876061edf604bd59b6331f58ea3d7715257813d58d9e287f91ca9c890d"
    sha256 cellar: :any, arm64_linux:       "bebbbfd9d793cc6d9476252e2905323014686f19510e06432c2c60e3567fb33b"
    sha256 cellar: :any, x86_64_linux:      "e8633e20453ca205925a70a4bda2bd6178cf9c9e76b24b84940fddd5710c3c7d"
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
