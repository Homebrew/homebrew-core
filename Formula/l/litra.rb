class Litra < Formula
  desc "Control Logitech Litra lights from the command-line"
  homepage "https://github.com/timrogers/litra-rs"
  url "https://github.com/timrogers/litra-rs/archive/refs/tags/v3.4.2.tar.gz"
  sha256 "b2a39d36d3483a4e8ce652a4bf482c1632aed81dc40c9e425ce0fdf3f2da9ded"
  license "MIT"
  head "https://github.com/timrogers/litra-rs.git", branch: "main"

  bottle do
    manifest_sha256 "e35f6c99e9179534af3bf5fe73404be68948dbba0d2423e5475940d0c9e1bdcb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "227e39716d84774bcada29438d400aca277618f5dc2c20e6b1b497d58f78d728"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d7f945124d1085d4169e5c9263668f68187e72fb23488d6add77b691a78cc0cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e34c9eb1ec6da27090d3471339eb02d57d409d25e07f036678c56d3275509fd"
    sha256 cellar: :any,                 arm64_linux:       "aa64e7808bfdda9fb254af2e55597f058523d4502bb86a948defb20245aa2924"
    sha256 cellar: :any,                 x86_64_linux:      "e0b31990f531d3d6f916e40129e07b863e9c8be0e05f380544d004b39f6148f8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "hidapi"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Update to use system hidapi for linux build, upstream pr, https://github.com/timrogers/litra-rs/pull/210
    if OS.linux?
      inreplace "Cargo.toml",
                /^(\s*hidapi\s*=\s*)"([^"]+)"\s*$/,
                '\1{ version = "\2", default-features = false, features = ["linux-shared-hidraw"] }'
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/litra --version")
    assert_match "No Logitech Litra devices found", shell_output("#{bin}/litra devices")
  end
end
