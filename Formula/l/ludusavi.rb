class Ludusavi < Formula
  desc "Backup tool for PC game saves"
  homepage "https://github.com/mtkennerly/ludusavi"
  url "https://github.com/mtkennerly/ludusavi/archive/refs/tags/v0.32.2.tar.gz"
  sha256 "83c71d04b43b98631bf804093228f60992f4cee9172ae00157f05e2fa31c0d61"
  license "MIT"

  bottle do
    manifest_sha256 "cb98d2267e5fbdd67e329d6a4b488d2c0e3c0906003dcb0c8c39339625d532cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2f205e4196e92a3d2797bc9b2f4e3470c446e4f22567a778a3aec25969250826"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f14a4f3250e33875f0306f452d91746d1592e1cbd316b5bae992e3d085191848"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f23c7ec725ab974c333bea484da490de0e3e60cb04b237b96a218113f79d0aeb"
    sha256 cellar: :any,                 arm64_linux:       "45907b79a8c682417198223dcc10dc5334abd1a3ce96c9f3878514fbf46e1b9f"
    sha256 cellar: :any,                 x86_64_linux:      "b041dd5f19cea7c2ddbbec5d88c05da6a46628bcd62588aa2654184165ce4ea8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "glib"
    depends_on "gtk+3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ludusavi -V")
    assert_empty shell_output("#{bin}/ludusavi backups").strip
  end
end
