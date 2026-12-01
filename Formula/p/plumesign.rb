class Plumesign < Formula
  desc "Code signing and Mach-O inspection tool for iOS apps"
  homepage "https://github.com/claration/impactor"
  url "https://github.com/claration/impactor/archive/refs/tags/v2.7.3.tar.gz"
  sha256 "f8d401c5ed19c8e3117fbf0e4137d6d9d734b545a6a20527e00d096a7eff02c9"
  license all_of: ["MIT", "MPL-2.0"]
  head "https://github.com/claration/impactor.git", branch: "main"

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
