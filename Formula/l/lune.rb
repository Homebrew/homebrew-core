class Lune < Formula
  desc "Standalone Luau script runtime"
  homepage "https://lune-org.github.io/docs"
  url "https://github.com/lune-org/lune/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "7a09e5435d894689f1c481efe0edad6f04833302f99bfd648acef88c599d126b"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "fa873654f955e2b4d38876d37f42eb81e9be3b97a34b2deff655384ccc66ea0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c975360f958927a1a1784deb068b2630466e736d9f29e6e633abb528debb739c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7ab71518876c8f06068daa8ed74cb94858de786592a55593d9e8097aa8279cbe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d2a3f040732e8bebd11bf592721142299b552411546a3b0f7ecc319123cbc43"
    sha256 cellar: :any,                 arm64_linux:       "1227c983ef266279a4f5b53a15d72332d08f866a4503575e075c3c368c78bcfd"
    sha256 cellar: :any,                 x86_64_linux:      "05255475f56ef99305689161539616bb7aca226ef32438669b37468c6311af20"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--all-features", *std_cargo_args(path: "crates/lune")
  end

  test do
    (testpath/"test.lua").write("print(2 + 2)")
    assert_equal "4", shell_output("#{bin}/lune run test.lua").chomp
  end
end
