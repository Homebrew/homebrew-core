class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2027.1.1.tar.gz"
  sha256 "8ec5cad9d437e7c7664dd5d0a1f43fc4373d9ed938885da8d6b791486d4d3bf5"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "963e1b70bc028d9ffd7a1c800d83f4659a9eb2b548de8aae4da6ab79f8e10547"
    sha256               arm64_golden_gate: "1db480c28b0b177a3bd2bccae497d4e594f105512ccad6b1729e8255634cf7ab"
    sha256               arm64_tahoe:       "48a8cda2bdefe83649de08752a65e83c2b58350a11a4f1d77df8ce62f99aca2b"
    sha256               arm64_sequoia:     "206354554c91a7ae25f4101153b647b3aec5f7b5b285b64dacb63c333abfd1d8"
    sha256 cellar: :any, arm64_linux:       "fa5764a906dd6a01f97e5f17e857324220ce9fd729f179d0457900a4c01e30de"
    sha256 cellar: :any, x86_64_linux:      "b9d6fc5862cad87d3ccbd2a05ccb280c48089ff5b69b23a7de2cdac9852ee9ff"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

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
