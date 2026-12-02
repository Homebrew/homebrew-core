class SequoiaChameleonGnupg < Formula
  desc "Reimplementatilon of gpg and gpgv using Sequoia"
  homepage "https://sequoia-pgp.org"
  url "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/archive/v0.13.2/sequoia-chameleon-gnupg-v0.13.2.tar.bz2"
  sha256 "d47f1f3de84b222d62f6943a19dfbb034842ccd52eb6fe2629e66ba172c043e5"
  license "GPL-3.0-or-later"
  head "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "48505fd194b3ef7d2c4b880a22977e056d7a64e6cff0498fab2ad17920da9120"
    sha256 cellar: :any, arm64_golden_gate: "93af757aac95cca95f5a042304150b5e612136ec9b40792ea0c266f7bc8142a6"
    sha256 cellar: :any, arm64_tahoe:       "c403c015707526a39bdc30b276e39b3f43e529cfbd2331666d2cb0dcb5af5577"
    sha256 cellar: :any, arm64_sequoia:     "903fe6979be7521f9a3fc85fc09826112f6dce38f17bf0e2d5daf9d1eea0725d"
    sha256 cellar: :any, arm64_linux:       "fe69399f6b62619ea10b49c548fbce34e02d1431f688a819e35ae35e5fbd1a3f"
    sha256 cellar: :any, x86_64_linux:      "3979ab2c848f1acfe583bc76f213a5139f6857a453f9fd7ddd18da1ceb1a1280"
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
