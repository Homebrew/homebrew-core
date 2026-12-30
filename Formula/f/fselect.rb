class Fselect < Formula
  desc "Find files with SQL-like queries"
  homepage "https://fselect.rocks"
  url "https://github.com/jhspetersson/fselect/archive/refs/tags/0.10.5.tar.gz"
  sha256 "6bce95ce28acbba074c36911d176c0a38b6799010653afa1abc35084bad642b0"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1

  bottle do
    manifest_sha256 "3cad59b2e3d4820cb63c7e33749a0571305c4f27bcb4a9216d393f408aaf87f8"
    sha256 cellar: :any, arm64_golden_gate: "4ed2d718eca433311bed9f0358996edc7525f6fda3294c1f02a6863de28f3434"
    sha256 cellar: :any, arm64_tahoe:       "71d733cfad6f5d61a175ca37bac9d1e655ecb4a2eb9ae800c1e04625fab76218"
    sha256 cellar: :any, arm64_sequoia:     "7be6958fec0660c66619aa640b55bed5678aa4ec0d006ee0c95d4ce7bea8b09a"
    sha256 cellar: :any, arm64_linux:       "5a1a62ddd900189f40cf0bb48f8deb91fbbb6c0b8f14d77d523df91dcc239ea1"
    sha256 cellar: :any, x86_64_linux:      "57b8957327454747a5d4a6a14c4b72978f115de01e28f540088da80bfa1587f0"
  end

  depends_on "cmake" => :build # for libz-ng-sys
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  uses_from_macos "bzip2"

  # Support libgit2 2.0
  patch do
    url "https://github.com/jhspetersson/fselect/commit/b3f7834deb61eec92a811a9ff73646097df467d9.patch?full_index=1"
    sha256 "97a161275b44198f8c76640e41da67f3b884e6761770d8fdb89c1d7509086504"
    type :unofficial
    resolves "https://github.com/jhspetersson/fselect/pull/188"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    touch testpath/"test.txt"
    cmd = "#{bin}/fselect name from . where name = '*.txt'"
    assert_match "test.txt", shell_output(cmd).chomp

    linked_libraries = [
      dep("libgit2").opt_lib/shared_library("libgit2"),
    ]
    linked_libraries.each do |library|
      assert Utils.binary_linked_to_library?(bin/"fselect", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
