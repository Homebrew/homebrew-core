class ZlibRs < Formula
  desc "C API for zlib-rs"
  homepage "https://github.com/trifectatechfoundation/zlib-rs/tree/main/libz-rs-sys-cdylib#libz-rs-sys-cdylib"
  url "https://github.com/trifectatechfoundation/zlib-rs/archive/refs/tags/v0.6.10.tar.gz"
  sha256 "a8a304c285d037b1cf224cdacb9aff1838a03a8cf8c3915d6c592043c0793a37"
  license "Zlib"
  head "https://github.com/trifectatechfoundation/zlib-rs.git", branch: "main"

  bottle do
    manifest_sha256 "8f4edb10a665a3348d28ab152cb327152e54f047f2f2bb0fe73cd07028a2227c"
    sha256 cellar: :any, arm64_golden_gate: "7ff83ca831c63f5fd540f74b9f718c9101577941d436023e67f753ebcb0a6bc2"
    sha256 cellar: :any, arm64_tahoe:       "df1f84bb926c12dfbdc411b5920864c6246ca587001a35dafce32ba94e152fd9"
    sha256 cellar: :any, arm64_sequoia:     "bd4e0d4865b771b99c28a0b845ca0144c3ba59b17ad476ebd2f7d3193a9f48a1"
    sha256 cellar: :any, arm64_linux:       "3e21a65f387e6a8ef4ba14349afb2acd3004f515c0110c6d39d9d7f2671827f0"
    sha256 cellar: :any, x86_64_linux:      "dd3638b96446d833febae07262d80e683884629cfe5a3d5442b128990b97c04b"
  end

  depends_on "cargo-c" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat" => :test
  end

  # https://zlib.net/zlib_how.html
  resource "zpipe.c", :test do
    url "https://raw.githubusercontent.com/trifectatechfoundation/zlib-rs/refs/tags/v0.6.2/libz-rs-sys-cdylib/zpipe.c"
    sha256 "4fd3b0b41fb8da462d28da5b3e214cc6f4609205b38aaee1e20524b57124f338"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "libz-rs-sys-cdylib/Cargo.toml"
  end

  def install
    # https://github.com/trifectatechfoundation/zlib-rs/tree/main/libz-rs-sys-cdylib#-cllvm-args-enable-dfa-jump-thread
    ENV.append_to_rustflags "-Cllvm-args=-enable-dfa-jump-thread"
    cd "libz-rs-sys-cdylib" do
      system "cargo", "cinstall", "--jobs", ENV.make_jobs.to_s, "--prefix", prefix, "--libdir", lib, "--release"
    end
  end

  test do
    testpath.install resource("zpipe.c")
    ENV.append_to_cflags "-I#{formula_opt_include("zlib-ng-compat")}" if OS.linux?
    system ENV.cc, "zpipe.c", *ENV.cflags.to_s.split, "-L#{lib}", "-lz_rs", "-o", "zpipe"

    text = "Hello, Homebrew!"
    compressed = pipe_output("./zpipe", text, 0)
    assert_equal text, pipe_output("./zpipe -d", compressed, 0)
  end
end
