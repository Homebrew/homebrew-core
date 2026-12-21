class Pgbackrest < Formula
  desc "Reliable PostgreSQL Backup & Restore"
  homepage "https://pgbackrest.org"
  url "https://github.com/pgbackrest/pgbackrest/releases/download/release/2.60.2/pgbackrest-2.60.2.tar.gz"
  sha256 "eef41e7fdafb9259fcbc5ffe7353933b25fbf8ddcafff5ad6ad8d5d1281b3857"
  license "MIT"

  bottle do
    manifest_sha256 "d9627c44deb97c760cb9dae9f51fa85b52aae900dffb9c01de47061dd3c4401f"
    sha256 cellar: :any, arm64_golden_gate: "08e05c22fca3aed596a995699636057d8f9f8b47fe7e465ec09436e06445d9f5"
    sha256 cellar: :any, arm64_tahoe:       "bf0faa9b0c0c026a5206b67c84f19d9e176bae50ded84c3dc680c9bed75f18fb"
    sha256 cellar: :any, arm64_sequoia:     "3349a9fbd348bf45c04aded03ac2f35cc122f4f4d66dafe92b2d682ed351e64c"
    sha256 cellar: :any, arm64_linux:       "f40d629d9ec0c8133f49700c208b4d854ba12f90a9c456b56633d305326e14bf"
    sha256 cellar: :any, x86_64_linux:      "48a48e3a0715e89378fa43b06cfba70b36b303898df7a1d9445c0ecba395e2f1"
  end

  depends_on "cmake" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libpq"
  depends_on "libssh2"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "libxml2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath(target: formula_opt_lib("libpq"))}" if OS.linux?

    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    output = shell_output("#{bin}/pgbackrest info")
    assert_match "No stanzas exist in the repository.", output
  end
end
