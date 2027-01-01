class Audiowaveform < Formula
  desc "Generate waveform data and render waveform images from audio files"
  homepage "https://codeberg.org/chrisn/audiowaveform"
  url "https://codeberg.org/chrisn/audiowaveform/archive/1.11.1.tar.gz"
  sha256 "cf827d835efe4edb48c16f48be7a9502d7572c9d6f92f811af5238d64b36bda2"
  license "GPL-3.0-only"
  revision 2

  bottle do
    manifest_sha256 "0018d2d924e6aa2c45913c93613710c3bc2677010e90b24a70a139f9aa0bae57"
    sha256 cellar: :any, arm64_golden_gate: "ba6445075089b06f860c8cb1b023f6849ccd1ce6a062dcba12cc21f7cbc05e63"
    sha256 cellar: :any, arm64_tahoe:       "9d82f3473475810e020ec50342341bb9d43e9c367e5598e12eae5325c66208b6"
    sha256 cellar: :any, arm64_sequoia:     "e0ce2c6ec2f1c03a63c171eb624833c3bec1f342531f1ad06ce0597f817c31fd"
    sha256 cellar: :any, arm64_linux:       "37e4dbc73f13e9df1062c165838e90042387f515079bd6e822f3971dc51a39a3"
    sha256 cellar: :any, x86_64_linux:      "cff2ec813bdd119f6406559ac7be7c8db1c791a500d15656efeee93ed88528b7"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "gd"
  depends_on "libid3tag"
  depends_on "libsndfile"
  depends_on "mad"

  deny_network_access!

  def install
    cmake_args = %w[-DENABLE_TESTS=OFF]
    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"audiowaveform", "-i", test_fixtures("test.wav"), "-o", "test_file_stereo.png"
    assert_path_exists testpath/"test_file_stereo.png"
  end
end
