class SequoiaSqv < Formula
  desc "Simple OpenPGP signature verification program"
  homepage "https://sequoia-pgp.org/"
  url "https://gitlab.com/sequoia-pgp/sequoia-sqv/-/archive/v1.6.0/sequoia-sqv-v1.6.0.tar.bz2"
  sha256 "79c8d9fa918dab2aa8a8b432608e8bae7e58df230ed528c748ffd6b9081280dd"
  license "LGPL-2.0-or-later"
  compatibility_version 1
  head "https://gitlab.com/sequoia-pgp/sequoia-sqv.git", branch: "main"

  bottle do
    manifest_sha256 "59a26237be6a5702b0b76180a839a67f22f4e9a5b242dcf2830ee6563314bd51"
    sha256 cellar: :any, arm64_golden_gate: "ed185eb0bb5b8119193955e326a043bae2d897032b34aa2a1f4f39d86f52df33"
    sha256 cellar: :any, arm64_tahoe:       "e4cfa68d0e23506ef35026e7656c4063e50fdb4e063b501368e04c2368fa285c"
    sha256 cellar: :any, arm64_sequoia:     "53352b7d65f659005d3da60e35984ab4dcc3bfe49ce89dafab91e4dea0a3ec09"
    sha256 cellar: :any, arm64_linux:       "9e460e49f006db0b23947505eed0551e362cbe70e107e792dfec14e359b6ecd6"
    sha256 cellar: :any, x86_64_linux:      "c6a061e31395edcda1b3ca6a2668c1e391a8d0d3499dac5a8b182d9158506a03"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  depends_on "openssl@4"

  uses_from_macos "llvm" => :build # for libclang (bindgen)

  # Test needs to fetch stable tarball
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    ENV["ASSET_OUT_DIR"] = buildpath
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: "crypto-openssl")

    man1.install Dir["man-pages/*.1"]
    bash_completion.install "shell-completions/sqv.bash" => "sqv"
    zsh_completion.install "shell-completions/_sqv"
    fish_completion.install "shell-completions/sqv.fish"
  end

  test do
    # https://gitlab.com/sequoia-pgp/sequoia-sqv/-/blob/main/tests/not-before-after.rs
    keyring = "emmelie-dorothea-dina-samantha-awina-ed25519.pgp"
    sigfile = "a-cypherpunks-manifesto.txt.ed25519.sig"
    testfile = "a-cypherpunks-manifesto.txt"
    stable.stage { testpath.install Dir["tests/data/{#{keyring},#{sigfile},#{testfile}}"] }

    output = shell_output("#{bin}/sqv --keyring #{keyring} #{sigfile} #{testfile}")
    assert_equal "8E8C33FA4626337976D97978069C0C348DD82C19\n", output

    output = shell_output("#{bin}/sqv --keyring #{keyring} --not-before 2018-08-15 #{sigfile} #{testfile} 2>&1", 1)
    assert_match "created before the --not-before date", output
  end
end
