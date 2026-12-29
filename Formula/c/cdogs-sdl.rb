class CdogsSdl < Formula
  desc "Classic overhead run-and-gun game"
  homepage "https://cxong.github.io/cdogs-sdl/"
  url "https://github.com/cxong/cdogs-sdl/archive/refs/tags/2.5.0.tar.gz"
  sha256 "18b594e85af9986b7e895aba0f72de05bdf0c73c808653ecd004c45c1842f147"
  license "GPL-2.0-or-later"
  head "https://github.com/cxong/cdogs-sdl.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "0e5522b3ae3a38a2fb814c50432681d7cc97080873085e3fc8965f619140e57d"
    sha256 arm64_golden_gate: "30009b28a8ac5a790526e0aba855bf8c8ae1e3dda10871df788e9ac47c35fee9"
    sha256 arm64_tahoe:       "3a9115dc77fa9310984713ae5e085e57bdbe23319168815fa770bde771964bf4"
    sha256 arm64_sequoia:     "0801f184bda996cb6009b825d4ee48e659ae80b22289c4e9e9dbf5f2bf66581f"
    sha256 arm64_linux:       "c8d962a02f255cf1514979747663e4c69e5f42ee2352be6a04540b40820f1865"
    sha256 x86_64_linux:      "e87b48e451be20697d88bb5cf191670cec4fd7df6d63bb770ad9f72cfeb6bdf6"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "enet"
  depends_on "sdl2-compat"
  depends_on "sdl2_mixer"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCDOGS_DATA_DIR=#{pkgshare}/",
                    "-DUSE_SHARED_ENET=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"

    bin.install %w[build/src/cdogs-sdl build/src/cdogs-sdl-editor]
    pkgshare.install %w[data dogfights graphics missions music sounds]
    doc.install Dir["doc/*"]
  end

  test do
    with_test_process(bin/"cdogs-sdl") do
      max_sleep_time = 90
      time_slept = 0
      time_slept += sleep(5) while !(testpath/".config/cdogs-sdl").exist? && time_slept < max_sleep_time

      assert_path_exists testpath/".config/cdogs-sdl"
    end
  end
end
