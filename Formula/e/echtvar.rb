class Echtvar < Formula
  desc "Rapid variant annotation and filtering"
  homepage "https://academic.oup.com/nar/advance-article/doi/10.1093/nar/gkac931/6775383"
  url "https://github.com/brentp/echtvar/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "44ad4bf495ac785eec9165ff331ed5b9f8c84984f24dde293c96394175aeb9a6"
  license "MIT"

  bottle do
    manifest_sha256 "db5f0d75f955494bccdcb7a3dffc04ed3b892f87b5e672c96cefeebe61b74d32"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09c26ea1187982c5b01ed05db05e534e3503edd41db54105e2a3c52520d4fe97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c2ab958ac5ab959ddbfdd3561aa5635e4d621b684b42da3325795e90cb78f2a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ee9da5f373f0420500941512d49953fc6e561fd11d3f89464e1e6ee590cb20a"
    sha256 cellar: :any,                 arm64_linux:       "60a831c909205cc4639d9410cc4fa45b0c3c242a5b557fa50e1033e1ee38f49c"
    sha256 cellar: :any,                 x86_64_linux:      "18bfcd93c0ce82e09a9dbde0d9b04a23be6d7e84332fac89d4d4bf174730d19d"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2" => :build
  uses_from_macos "llvm" => :build # for `libclang`, used by `hts-sys` bindgen
  uses_from_macos "xz" => :build
  uses_from_macos "python" => :test
  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Resource to avoid building bundled curl, xz and zlib-ng
  # Issue ref: https://github.com/rust-bio/hts-sys/issues/23
  resource "hts-sys" do
    url "https://static.crates.io/crates/hts-sys/hts-sys-2.2.1.crate"
    sha256 "fc7e68eb880b02c80cfb41e8dc7904062a3ea7e27b7c4556e88d648dd2f038da"
  end

  deny_network_access!

  def fetch
    # `Cargo.lock` file is ignored
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
    resource("hts-sys").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # portable_simd feature requires nightly.
    # Use a stable-Rust stub to keep the CLI buildable without nightly.
    ENV["RUSTC_BOOTSTRAP"] = "1" if Hardware::CPU.intel?
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm") if OS.linux?

    # Use system curl and zlib instead of building bundled curl, OpenSSL, xz and zlib-ng
    resource("hts-sys").stage("hts-sys")
    inreplace "hts-sys/Cargo.toml" do |s|
      s.gsub!(/^features = \[\n\s*"static-curl",\n\s*"static-ssl",/, "features = [")
      s.gsub!(/^features = \["static"\]$/, "")
      s.gsub!(/^features = \[\n\s*"zlib-ng",\n\s*"static",\n\]$/, "")
    end

    system "cargo", "install", "--config", 'patch.crates-io.hts-sys.path="hts-sys"', *std_cargo_args
    pkgshare.install "tests"
  end

  test do
    cp_r pkgshare/"tests/.", testpath
    python = which("python3")
    system python, "make-vcf.py", "2"
    system bin/"echtvar", "encode", "test.zip", "test0.hjson", "generated-subset0.vcf"
    assert_path_exists "test.zip"
  end
end
