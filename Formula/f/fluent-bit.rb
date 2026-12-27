class FluentBit < Formula
  desc "Fast and Lightweight Logs and Metrics processor"
  homepage "https://fluentbit.io"
  url "https://github.com/fluent/fluent-bit/archive/refs/tags/v5.2.2.tar.gz"
  sha256 "197b4a9ed7a0ca75ad7aa3cf19f376b3b1191b8d1d8ff215f85f6ebcbec411c2"
  license "Apache-2.0"
  head "https://github.com/fluent/fluent-bit.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e1c4b65bbf040a58d0830b324cf23fcdf0a1f3e83674fd39f77e3a8180d495f7"
    sha256 cellar: :any, arm64_golden_gate: "a1e3766ef7cb248480c3eef56f1b78fc6d9cf157386d8c5b181cf9622b624074"
    sha256 cellar: :any, arm64_tahoe:       "5424e1adc1882ce018522ae8d04cccd83423e4bb2819bcd5b44c6e7727a35242"
    sha256 cellar: :any, arm64_sequoia:     "939062e37ec1113b2924e85723c60787a9a751b44330f1e06355b421d955afe7"
    sha256 cellar: :any, arm64_linux:       "b89280b4b3c109f4062c530a9cf05d7fb52dc1b423603fcab42d161151a4dc1d"
    sha256 cellar: :any, x86_64_linux:      "99b4c718d08cdc6832f496c4a82e6a74a51fed1ea539f979065524a3ca3a50d1"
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
