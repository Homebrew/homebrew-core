class Echtvar < Formula
  desc "Rapid variant annotation and filtering"
  homepage "https://academic.oup.com/nar/advance-article/doi/10.1093/nar/gkac931/6775383"
  url "https://github.com/brentp/echtvar/archive/refs/tags/v0.2.5.tar.gz"
  sha256 "c952bc30c48bf54918abaa86f977aa74c1a15f4fe017e603ea095ffb7bd4dea4"
  license "MIT"

  bottle do
    manifest_sha256 "5387aad8543590515b2deea423319257fb06ae8b43f5813e8fc117c736e218d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e3fba441c8ec59180325a223bcba6e810da6b3aa9947ad77e46e6811008ef4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd989313ce034a15c4a94dfcc15ac4b983863f4a2b9ad2f1f06a7a76e2257379"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a4b90546d3541aadb3ace0711b0bedc0949ce99ad3500c0fb0c50497caef68f"
    sha256 cellar: :any,                 arm64_linux:       "a5f97dcbe2a08c00a36cc2c7aa3c64b994d9c9ba6bf48993b950392dceb72c02"
    sha256 cellar: :any,                 x86_64_linux:      "10808a680e9083393764f672e641c4f9fae200ade66e0ad176fba30690c010cf"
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
