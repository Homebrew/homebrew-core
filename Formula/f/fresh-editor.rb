class FreshEditor < Formula
  desc "Text editor for your terminal: easy, powerful and fast"
  homepage "https://sinelaw.github.io/fresh/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.13.tar.gz"
  sha256 "a14a1d122f0fafe461ec3946b37629fbe318593c6598b4f7d3dba80aafd3b1cc"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "a06e98b1e174e9364dcf773fab46bec43747f0c3fcf3a2895481c437ccc711c6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f43f54bdda9ff6646d91e20a4c6786208de9e401a311543b9f0c167a8c0d362"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb749d55ed08c30f0e679914f4ec0be0de3dea6dc546d870a9ecac8560adcf19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47f9d3a6cb859ab5a7a71f7e055a01c754a40ae85fc8c8d87d87174c38d6bc7c"
    sha256 cellar: :any,                 arm64_linux:       "418e77b7a9a93a065e0c50630abc165e6244731d16aed976db86fb1111079607"
    sha256 cellar: :any,                 x86_64_linux:      "a31c97737fcc4de30cae5efcdfd8925dd6f10687347e2d476ae4770de375ceb5"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang to build rquickjs-sys

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/fresh-editor")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fresh --version")
    assert_equal "high-contrast", JSON.parse(shell_output("#{bin}/fresh --dump-config"))["theme"]
  end
end
