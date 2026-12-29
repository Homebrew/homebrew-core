class Yacas < Formula
  desc "General purpose computer algebra system"
  homepage "https://www.yacas.org/"
  url "https://github.com/grzegorzmazur/yacas/archive/refs/tags/v26.12.0.tar.gz"
  sha256 "d96bd30c73ed6dae222adc436714db85da69d1fb032db4d24d29a99469c407f6"
  license "LGPL-2.1-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "79234d485213463bb1e0930e09875b535a085ac8948577a2b21e716ae5d6430a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c8a15d8045ddbf1f7b27fe1d7f4eeff1fadcd20f735a3ba1f77d317ca3059a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a8b658cbf16d46fc9c8284203475de7487cdd16120d1e32af3334a71b9cbb31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc6a29cf051c3fe413734f62fe49f1e06cbc42e8243e79ed514848dea52304a8"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "e69c83a63df9eca3faea3eb16d4da83777c516946634f11010218cfe3880e8e5"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "ae76071faf78ed8f1587d59f8c0824e1b2771441b74f0ec407eec3dee48d4e8b"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "bd6b1d30d48f91c16cf3ca17747ca75fc7c1b12a3f01a6403ba1cf91cca898a5"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "143e5dae60ab7011781c9b6f3ce1be4e90f8b1f6914736a8d6ab941a1bacdaf0"
    sha256 cellar: :any_skip_relocation, sonoma:            "4db9a0ab3d4901693dace66c15c4cc089057e23a589cee0174e7926fd07dc27e"
    sha256 cellar: :any_skip_relocation, ventura:           "545dfeabd4103387c097ac475250b0dc63d03eaf5f552a5f846e621dc2b166d1"
    sha256 cellar: :any_skip_relocation, monterey:          "bb3448a3fa65b7a2f59240f7d434354e1a4c353ac37721e3c9490e6ce9067b7e"
    sha256 cellar: :any_skip_relocation, big_sur:           "3a0cccf6e345290321cf12858a60f9fd3ccbc3e7f05ad30f544d61b2946566b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2f451d69b6a8e395921daba81adfa55b8bb7230c4a4ea1b6e524b9ba1fadcc14"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a754ab2fbf89ee984bdca70f8cdfec48f2323a8d4acba7813d7b7aa621df99d9"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    cmake_args = [
      "-DENABLE_CYACAS_GUI=OFF",
      "-DENABLE_CYACAS_KERNEL=OFF",
      "-DCMAKE_C_COMPILER=#{ENV.cc}",
      "-DCMAKE_CXX_COMPILER=#{ENV.cxx}",
    ]
    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "scripts"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yacas -v")
  end
end
