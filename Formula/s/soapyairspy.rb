class Soapyairspy < Formula
  desc "SoapySDR Airspy module"
  homepage "https://github.com/pothosware/SoapyAirspy/wiki"
  url "https://github.com/pothosware/SoapyAirspy/archive/refs/tags/soapy-airspy-0.2.1.tar.gz"
  sha256 "6170c8462a026282c48b89cadf70d93b671999b3930267442a1754e2a67248f2"
  license "MIT"
  head "https://github.com/pothosware/SoapyAirspy.git", branch: "master"

  depends_on "cmake" => :build
  depends_on "airspy"
  depends_on "soapysdr"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{formula_opt_bin("soapysdr")}/SoapySDRUtil --check=airspy")
    assert_match "Checking driver 'airspy'... PRESENT", output
  end
end
