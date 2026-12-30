class Yek < Formula
  desc "Fast Rust based tool to serialize text-based files for LLM consumption"
  homepage "https://github.com/mohsen1/yek"
  url "https://github.com/mohsen1/yek/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "1010f804ac6e535e0b626d6e4d947dde707d0d972398ab200e966c7f922378f4"
  license "MIT"
  revision 1
  head "https://github.com/mohsen1/yek.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cfb1d2a940b72038a567446ecaecf84a63366872cd3a8dc7354b35c3dbdb94f8"
    sha256 cellar: :any, arm64_golden_gate: "11fe60efc5c4353ea4412057d76ef60e2eb43cdfc9137f0bc244140538587acd"
    sha256 cellar: :any, arm64_tahoe:       "3946ed714bb89c18104ff05a26ed48a6791bbfe454abc007ce3880d6c597bd3b"
    sha256 cellar: :any, arm64_sequoia:     "a1bb536614b2ca91a1b69bdcbb4a17d2f66aebb99188f9699fe2f058f57575cc"
    sha256 cellar: :any, arm64_linux:       "6da92fc5f85618cfc25bdf6f1b6fb805ea977ecbe4fb5bf01421abf40aa2eb47"
    sha256 cellar: :any, x86_64_linux:      "bb61b0755b1310f8a623695ecc69b0f81db81d2f9742e84320dfa4d3e47eca59"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/prooflinedev/yek/pull/281
  depends_on "libssh2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Support system libgit2 1.9 and OpenSSL 4.
  patch do
    url "https://github.com/prooflinedev/yek/commit/9588c24b24fbf9f1724eee598d46823fdbf222ad.patch?full_index=1"
    sha256 "c3c2b5cde9a705d686e5f0952865752c0d2899ab54379ccc3e5e558a3d6c2573"
    type :unofficial
    resolves "https://github.com/prooflinedev/yek/pull/259"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yek --version")

    (testpath/"main.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>

      int main(void) {
        printf("%s\n", "Hello, world!");
        return EXIT_SUCCESS;
      }
    C
    expected_file = shell_output("#{bin}/yek --output-dir #{testpath}")
    assert_match ">>>> main.c", expected_file
  end
end
