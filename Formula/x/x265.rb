class X265 < Formula
  desc "H.265/HEVC encoder"
  homepage "https://github.com/Multicorewareinc/x265"
  url "https://github.com/Multicorewareinc/x265/releases/download/4.4/x265_4.4.tar.gz"
  sha256 "b33b181351b004994cc02a92b4d24f389c2d666caf5edb8a96a43422e0989aee"
  license "GPL-2.0-or-later"
  compatibility_version 3
  head "https://github.com/Multicorewareinc/x265.git", branch: "master"

  bottle do
    manifest_sha256 "fe4eeaf107050a3366b992adee0d0a5ff2648c0815bdefce7500ca31a8e07435"
    sha256 cellar: :any, arm64_golden_gate: "6d34d210d20ba4503be93f1bc758e3b20f82b8080d938efc77e13903bf924137"
    sha256 cellar: :any, arm64_tahoe:       "5e6cf8ee46f344d17fcfb1a2d5c5ac80b08e109d4b02f4965f8b5257175df5be"
    sha256 cellar: :any, arm64_sequoia:     "7268266dd001db61227e5d26196f2271398340de502672dea5867fc8b9844555"
    sha256 cellar: :any, arm64_linux:       "661891756857071d477a642f23ad838bb43bc9ea66a7b1fca3214fdbc55db936"
    sha256 cellar: :any, x86_64_linux:      "3bf8bfd9219635346ad4499a347efff176680f578e72d59778741a08b3a6c8e3"
  end

  depends_on "cmake" => :build

  on_intel do
    depends_on "nasm" => :build
  end

  resource "homebrew-test_video", :test do
    url "https://raw.githubusercontent.com/fraunhoferhhi/vvenc/master/test/data/RTn23_80x44p15_f15.yuv"
    sha256 "ecd2ef466dd2975f4facc889e0ca128a6bea6645df61493a96d8e7763b6f3ae9"
  end

  # downloads a test file
  allow_network_access! :test

  def install
    ENV.runtime_cpu_detection
    # Build based off the script at ./build/linux/multilib.sh
    args = %W[
      -DLINKED_10BIT=ON
      -DLINKED_12BIT=ON
      -DEXTRA_LINK_FLAGS=-L.
      -DEXTRA_LIB=x265_main10.a;x265_main12.a
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    args << "-DENABLE_SVE2=OFF" if OS.linux? && Hardware::CPU.arm?
    high_bit_depth_args = %w[
      -DHIGH_BIT_DEPTH=ON -DEXPORT_C_API=OFF
      -DENABLE_SHARED=OFF -DENABLE_CLI=OFF
    ]
    high_bit_depth_args << "-DENABLE_SVE2=OFF" if OS.linux? && Hardware::CPU.arm?

    (buildpath/"8bit").mkpath
    system "cmake", "-S", buildpath/"source", "-B", "10bit",
                    "-DENABLE_HDR10_PLUS=ON",
                    *high_bit_depth_args,
                    *std_cmake_args
    system "cmake", "--build", "10bit"
    mv "10bit/libx265.a", buildpath/"8bit/libx265_main10.a"

    system "cmake", "-S", buildpath/"source", "-B", "12bit",
                    "-DMAIN12=ON",
                    *high_bit_depth_args,
                    *std_cmake_args
    system "cmake", "--build", "12bit"
    mv "12bit/libx265.a", buildpath/"8bit/libx265_main12.a"

    system "cmake", "-S", buildpath/"source", "-B", "8bit", *args, *std_cmake_args
    system "cmake", "--build", "8bit"

    cd "8bit" do
      mv "libx265.a", "libx265_main.a"

      if OS.mac?
        system "libtool", "-static", "-o", "libx265.a", "libx265_main.a",
                          "libx265_main10.a", "libx265_main12.a"
      else
        system "ar", "cr", "libx265.a", "libx265_main.a", "libx265_main10.a",
                           "libx265_main12.a"
        system "ranlib", "libx265.a"
      end

      system "make", "install"
    end
  end

  test do
    resource("homebrew-test_video").stage testpath
    yuv_path = testpath/"RTn23_80x44p15_f15.yuv"
    x265_path = testpath/"x265.265"
    system bin/"x265", "--input-res", "360x640", "--fps", "60", "--input", yuv_path, "-o", x265_path
    header = "AAAAAUABDAH//w=="
    assert_equal header.unpack("m"), [x265_path.read(10)]

    assert_match "version #{version}", shell_output("#{bin}/x265 -V 2>&1")
  end
end
