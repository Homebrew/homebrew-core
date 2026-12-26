class Soapyremote < Formula
  desc "Use any Soapy SDR remotely"
  homepage "https://github.com/pothosware/SoapyRemote/wiki"
  url "https://github.com/pothosware/SoapyRemote/archive/refs/tags/soapy-remote-0.5.5.tar.gz"
  sha256 "aa6e63893fb608e640f1c9053e6d1f1307a02c19e4ecca9f274f28b3b87fa15a"
  license "BSL-1.0"

  bottle do
    manifest_sha256 "d7d42c2d2f63019ae682b313929ff5755f3235ad4fc67b444c4aad1dabdcf8be"
    sha256 cellar: :any, arm64_golden_gate: "aa53f54f990ce2398af637f013e0fdc9ecf0529c7e851dabd5ee1f2bd8922f3a"
    sha256 cellar: :any, arm64_tahoe:       "79774a798e002b42a1963fb342fa35a603301eca623ba4b31eeea20dd025d5fe"
    sha256 cellar: :any, arm64_sequoia:     "c50a5f38b8ccc35a2c3018c1bb4219ee949ec8434a9168abdae2ad1d141399a8"
    sha256 cellar: :any, arm64_linux:       "049c23123963b5a0afa75cbd4527b57d74b3049d1aa77538e970846b4d2b638c"
    sha256 cellar: :any, x86_64_linux:      "e07ef1ad54714c46978f6ea6546dc892815a73969579024c3e5ec9180dd0e386"
  end

  depends_on "cmake" => :build
  depends_on "soapysdr"

  deny_network_access!

  def install
    # Workaround to build with CMake 4
    args = %w[-DCMAKE_POLICY_VERSION_MINIMUM=3.5]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{formula_opt_bin("soapysdr")}/SoapySDRUtil --check=remote")
    assert_match "Checking driver 'remote'... PRESENT", output
  end
end
