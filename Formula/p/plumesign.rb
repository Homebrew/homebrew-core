class Plumesign < Formula
  desc "Code signing and Mach-O inspection tool for iOS apps"
  homepage "https://github.com/claration/impactor"
  url "https://github.com/claration/impactor/archive/refs/tags/v2.7.3.tar.gz"
  sha256 "f8d401c5ed19c8e3117fbf0e4137d6d9d734b545a6a20527e00d096a7eff02c9"
  license all_of: ["MIT", "MPL-2.0"]
  head "https://github.com/claration/impactor.git", branch: "main"

  bottle do
    manifest_sha256 "00aa286fc8b7c4d958e3e79c673c7286c11bdc7f3078b60a474089c1288a1061"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "531f58ce16ea56d8cf8b898a40bdb6feea157bb00d66d48e3869924fd1decf60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e838c1fe62bd222a571831d250549d647e4b05a3630fa995b1fc245137868c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aecb03de41d224df227f73638efd8b1a29859efb3f4b946076eebd5c12914006"
    sha256 cellar: :any,                 arm64_linux:       "01008edf3f57f106e2a5c5c11b68bf7247c6a83afd0e3f90bfd06bff79fc7d9e"
    sha256 cellar: :any,                 x86_64_linux:      "6e3decb387569366e07a67dec8b688eff0f1f29a64e9986c9c5e5030bb46b8cb"
  end

  deprecate! date: "2026-12-27", because: :repo_archived
  disable! date: "2027-12-27", because: :repo_archived

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "zstd" => :build

  uses_from_macos "bzip2" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["ZSTD_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args(path: "apps/plumesign")
    prefix.install "crates/plume_core/LICENSE" => "LICENSE-MPL-2.0"
  end

  test do
    cp test_fixtures("mach/a.out"), testpath
    ENV["RUST_LOG"] = "warn"
    assert_equal "/usr/lib/libSystem.B.dylib", shell_output("#{bin}/plumesign mach-o a.out --list-dylibs").strip
  end
end
