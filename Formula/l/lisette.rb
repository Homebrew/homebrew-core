class Lisette < Formula
  desc "Language inspired by Rust that compiles to Go"
  homepage "https://lisette.run"
  url "https://github.com/ivov/lisette/archive/refs/tags/lisette-v0.13.2.tar.gz"
  sha256 "331ebfca7e27f00df831d364d5be2083570ed6cbb876942d7e9b1c92de145dcb"
  license "MIT"
  head "https://github.com/ivov/lisette.git", branch: "main"

  livecheck do
    url :stable
    regex(/^lisette[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "668b7ce61d14a725049790a211b4ebd56dc99722e4a2e95e823407b588a2211b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3726522777461baeed98766a733baecb067246647c3377b00b684e35c143840d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac9e6cc7fa68621bdb873f81e9fc1fa077c1d46fcb0ce5d619a61ce23f228973"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "302c386d45d7cae8b25ce68adf08c83ccb46827514b23cef1b688f21c80657ad"
    sha256 cellar: :any,                 arm64_linux:       "546132c7a2856a289168af111a7c041b96a9e7fcdd03fc7a3f0468593faf4384"
    sha256 cellar: :any,                 x86_64_linux:      "00c25be4a12d57ac8b8cae7a4930b1fe3eaf928c42da9d39ef23e63086b1a10c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    generate_completions_from_executable(bin/"lis", "complete")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lis version")

    (testpath/"hello.lis").write <<~LIS
      import "go:fmt"

      fn main() {
        fmt.Println("hello")
      }
    LIS
    system bin/"lis", "check", testpath/"hello.lis"
  end
end
