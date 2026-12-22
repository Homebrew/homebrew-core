class Nvtop < Formula
  desc "Interactive GPU process monitor"
  homepage "https://github.com/Syllo/nvtop"
  url "https://github.com/Syllo/nvtop/archive/refs/tags/4.0.0.tar.gz"
  sha256 "768d0f8f0d60c01cff8bdc78d5913f3be2e0fb0ecaa65aab7386307d8def3bff"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "a22253772295be67593f5a0825ab19663f3e91ab9313b1cb728939845bce1dec"
    sha256 cellar: :any, arm64_golden_gate: "7ffd1a85edac4c6bc579428979a1137f2de05ac46e2f8b07bb11f7d97828b0ac"
    sha256 cellar: :any, arm64_tahoe:       "b4d0debe62742c06fb4db7b5eea7e1051e9664419b0d21cd830c3a7c745fc395"
    sha256 cellar: :any, arm64_sequoia:     "fc0d35ed5ea95567c77b50c7c551d3301649fbeb7426bb8fc5d02e68627e6f3d"
    sha256 cellar: :any, arm64_linux:       "03c0da3974bc081907d75f92b490b61287255b710350e0ead11b9b4ccb5d4390"
    sha256 cellar: :any, x86_64_linux:      "c997a587db2fa6920bb8530dee04104dd8ce8acad86667d3d77bc37870a330f2"
  end

  depends_on "cmake" => :build
  uses_from_macos "ncurses"

  on_linux do
    depends_on "libdrm"
    depends_on "systemd"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # nvtop is a TUI application
    assert_match version.to_s, shell_output("#{bin}/nvtop --version")
  end
end
