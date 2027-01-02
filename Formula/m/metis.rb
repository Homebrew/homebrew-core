class Metis < Formula
  desc "Programs that partition graphs and order matrices"
  homepage "https://github.com/KarypisLab/METIS"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KarypisLab/METIS.git", branch: "master"

  stable do
    url "https://github.com/KarypisLab/METIS/archive/refs/tags/v5.2.1.tar.gz"
    sha256 "1a4665b2cd07edc2f734e30d7460afb19c1217c2547c2ac7bf6e1848d50aff7a"

    # Backport to build with latest CMake
    patch do
      url "https://github.com/KarypisLab/METIS/commit/350931887dfc00c2e3cb7551c5abf30e0297126a.patch?full_index=1"
      sha256 "1cda50eacbe5b43051f5115a9ce4d08b39e2380a1253a018356169ba617394d8"
      type :backport
    end

    # Backport to fix shared library build
    patch do
      url "https://github.com/KarypisLab/METIS/commit/d35827857a71f0579b1d46e4c15935af3e4f8927.patch?full_index=1"
      sha256 "adedf2fdbb3234e0bda41627b31777b2c4975987cb7eaacbe99d89e6d4075c38"
      type :backport
    end
  end

  bottle do
    manifest_sha256 "22ffcb2a08ba040dd982abf83d5110cedb70e19aab0ec6b2fa883ea93c73c358"
    sha256 cellar: :any,                 arm64_golden_gate: "ec08324c8e8c70f1c002ddd379f7c8b9e8076c999a8abe5e41d869add5554187"
    sha256 cellar: :any,                 arm64_tahoe:       "dbb37a32bc124a76fd9496b0e95f49b1bb48b1dfe72dc398991569156193d07e"
    sha256 cellar: :any,                 arm64_sequoia:     "60ef633238eb902353465719c36fb64c5a325f823a203c1079c3e0358f72fd79"
    sha256 cellar: :any,                 arm64_sonoma:      "d1b85dedb77b4a578a06ba705e759768f3ad832fb744669e06f97bd233bf82ff"
    sha256 cellar: :any,                 arm64_ventura:     "5bea2beeae9e3394cc675df14dc30e078b6ed575f0bad4c05717ee3f75ed4aee"
    sha256 cellar: :any,                 arm64_monterey:    "9924dff9c2995788c3e69a1affb9931035b66af7b2fef57fedbb0b2f14071d9f"
    sha256 cellar: :any,                 arm64_big_sur:     "ea93856908a2c1c60023dd2f849339d479b20ab4ae6d51623f9496f64993ca20"
    sha256 cellar: :any,                 sonoma:            "daaf2366f0870fd9cf13446d1dee1a8a9bfebb742748fee2911cfabe1e53407f"
    sha256 cellar: :any,                 ventura:           "19688362378a05d974db2c6552376ef5b952b5c2b5bc27dde34c23ab27f5736b"
    sha256 cellar: :any,                 monterey:          "53ceaf6862363106724577ff6568285ba22ff97ef8849eeb7ec0a8e589ef7ff2"
    sha256 cellar: :any,                 big_sur:           "bca0197271b673ba235c37334494b47250c9732e9a0164d8ee79948fc3cd4308"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8703574aca9ad47530cd56fdb31ec1e24b16643390a0cda290e19271a9a47690"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d8daac6acbeaad9583ff26d72a8ad440ac41efb8656973213902bdfe66cd61e6"
  end

  depends_on "cmake" => :build
  depends_on "gklib"

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath}"

    system "make", "config", "prefix=#{prefix}", "shared=1", "gklib_path=#{formula_opt_prefix("gklib")}"
    system "make", "install"

    pkgshare.install "graphs"
  end

  test do
    ["4elt", "copter2", "mdual"].each do |g|
      cp pkgshare/"graphs/#{g}.graph", testpath
      system bin/"graphchk", "#{g}.graph"
      system bin/"gpmetis", "#{g}.graph", "2"
      system bin/"ndmetis", "#{g}.graph"
    end
    cp [pkgshare/"graphs/test.mgraph", pkgshare/"graphs/metis.mesh"], testpath
    system bin/"gpmetis", "test.mgraph", "2"
    system bin/"mpmetis", "metis.mesh", "2"
  end
end
