class FluentBit < Formula
  desc "Fast and Lightweight Logs and Metrics processor"
  homepage "https://fluentbit.io"
  url "https://github.com/fluent/fluent-bit/archive/refs/tags/v5.2.3.tar.gz"
  sha256 "e438e79e84ade3d421379c23bb25f32b82af56728d02640855cb686033345595"
  license "Apache-2.0"
  head "https://github.com/fluent/fluent-bit.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "02d639ae1ab383763bb5b1faa126f87235088227e0fb81fc48cc26bec2e5ba9f"
    sha256 cellar: :any, arm64_golden_gate: "b72ffe654fc1e407d26af3b82e18b5eec3f90549c1cde0a2eb281631710c8817"
    sha256 cellar: :any, arm64_tahoe:       "d39377bb24e265a8334cc32bf8bac6b58059d57305b31666855e7425d199ef5c"
    sha256 cellar: :any, arm64_sequoia:     "b91a636da69d607ade0f17d08aa1237fb48613f6765235861626127f6d657f02"
    sha256 cellar: :any, arm64_linux:       "55791ac0ffd77e7e27aa79df2d9f7e11246cdbc9a1d96df3bb81146d7846d192"
    sha256 cellar: :any, x86_64_linux:      "416a0b629e6bdebe8478232557658305f4e370c4c933a9ef12b377334c80356e"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "flex" => :build
  depends_on "pkgconf" => :build

  depends_on "libyaml"
  depends_on "luajit"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Prevent fluent-bit to install files into global init system
    # For more information see https://github.com/fluent/fluent-bit/issues/3393
    inreplace "src/CMakeLists.txt", "if(NOT SYSTEMD_UNITDIR AND IS_DIRECTORY /lib/systemd/system)", "if(False)"
    inreplace "src/CMakeLists.txt", "elseif(IS_DIRECTORY /usr/share/upstart)", "elif(False)"

    args = %w[
      -DFLB_PREFER_SYSTEM_LIB_LUAJIT=ON
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{bin}/fluent-bit -V").chomp
    assert_match "Fluent Bit v#{version}", output
  end
end
