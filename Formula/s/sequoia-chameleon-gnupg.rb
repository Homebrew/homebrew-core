class SequoiaChameleonGnupg < Formula
  desc "Reimplementatilon of gpg and gpgv using Sequoia"
  homepage "https://sequoia-pgp.org"
  url "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/archive/v0.13.2/sequoia-chameleon-gnupg-v0.13.2.tar.bz2"
  sha256 "d47f1f3de84b222d62f6943a19dfbb034842ccd52eb6fe2629e66ba172c043e5"
  license "GPL-3.0-or-later"
  head "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg.git", branch: "main"

  bottle do
    manifest_sha256 "32d085100e6564c1e11fc1ba7889529540b95326f8183868cb317666ca395456"
    sha256 cellar: :any, arm64_golden_gate: "8a4f4eac5034eb999257459c35436851b7c08066d956283396432145443a0e0f"
    sha256 cellar: :any, arm64_tahoe:       "f9fd76763c64445ce5af6acc9d3b7b2e8617209ebbc4995edd2685942e33de28"
    sha256 cellar: :any, arm64_sequoia:     "11781e372b32df3ab21a2068a1d01dad3091acb08c80c883b72ef95edbae0d35"
    sha256 cellar: :any, arm64_linux:       "1007e72cbf766873b420059131a8a3b8438b5b0e780b9ffc61f143cf98200680"
    sha256 cellar: :any, x86_64_linux:      "1c2887182e5e7a0a8cf7e8796fbcdb70a3cdcb6d7966a86b0dce526b323631e4"
  end

  depends_on "capnp" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  depends_on "openssl@4"

  uses_from_macos "llvm" => :build
  uses_from_macos "bzip2"
  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    ENV["ASSET_OUT_DIR"] = buildpath

    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "crypto-openssl")
    man1.install Dir["man-pages/*.1"]

    zsh_completion.install "shell-completions/_gpg-sq"
    zsh_completion.install "shell-completions/_gpgv-sq"
    bash_completion.install "shell-completions/gpg-sq.bash" => "gpg-sq"
    bash_completion.install "shell-completions/gpgv-sq.bash" => "gpgv-sq"
    fish_completion.install "shell-completions/gpg-sq.fish"
    fish_completion.install "shell-completions/gpgv-sq.fish"
  end

  test do
    assert_match "Chameleon #{version}", shell_output("#{bin}/gpg-sq --version")

    output = pipe_output("#{bin}/gpg-sq --enarmor", test_fixtures("test.gif").read, 0)
    assert_match "R0lGODdhAQABAPAAAAAAAAAAACwAAAAAAQABAAACAkQBADs=", output
  end
end
