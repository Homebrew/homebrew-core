class BoostBcp < Formula
  desc "Utility for extracting subsets of the Boost library"
  homepage "https://github.com/boostorg/bcp"
  url "https://github.com/boostorg/boost/releases/download/boost-1.93.0/boost-1.93.0-b2-nodocs.tar.xz"
  sha256 "1baff5ff15cf3a36b09711761b2487bab4ad8a32b752419e60ea0c99ee04320f"
  license "BSL-1.0"
  head "https://github.com/boostorg/boost.git", branch: "master"

  livecheck do
    formula "boost"
  end

  bottle do
    manifest_sha256 "8162541a90b24cd327ebcabebbb26da6abfc463ae6831eeb44e6823e8b9ea805"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b4ef98c98396c12fbe34e78be4f0d4cabb1ed5eb0ba079ca619642671231b27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a2f1b7c990729eb5b05f55ae8506207c9fa2f1a6903b94e91e17761781e9b91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81efb0ffd46db49d1b4673ff2bd3e3601c2f8b063de876b6ad312965def85524"
    sha256 cellar: :any,                 arm64_linux:       "fc944393cb4f724ecaba29e3e85d4f76a0132d139f8b78611c08f111fbe6dc6a"
    sha256 cellar: :any,                 x86_64_linux:      "7532bfd6a0206771c4c3f4cd1f31ed28b49d1e8bc637fbe2c144d46002f2a596"
  end

  depends_on "boost-build" => :build
  depends_on "boost" => :test

  deny_network_access!

  def install
    cd "tools/bcp" do
      system "b2"
      prefix.install "../../dist/bin"
    end
  end

  test do
    system bin/"bcp", "--boost=#{formula_opt_include("boost")}", "--scan", "./"
  end
end
