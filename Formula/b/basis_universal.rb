class BasisUniversal < Formula
  desc "Basis Universal GPU texture codec command-line compression tool"
  homepage "https://github.com/BinomialLLC/basis_universal"
  url "https://github.com/BinomialLLC/basis_universal/archive/refs/tags/v3_0.tar.gz"
  sha256 "4c5fa42898d1c9bea74de6379fc900ce361b1122b96b0fc983b4a0bc22d18c22"
  license "Apache-2.0"
  head "https://github.com/BinomialLLC/basis_universal.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "ecd914b1d90ab611adf7abc26cf056c76c570805f2e4977d550159053760733f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38c3b7eecdef9f19be8148afc3179e9db4b7eded3bf336011771de8a0cacc57a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8bfd03511f7110d89626e854a831ba803288545f710a7a5e4db009f09082e08e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4f4c3c63ae1ee676ad24d6a536c76bfc8e515fd68970ed5dfc265702554a2b60"
    sha256 cellar: :any,                 arm64_linux:       "d8e39cbb89535a96f31c171942b24911fb985ac8f787350b50693be96a1d0d1e"
    sha256 cellar: :any,                 x86_64_linux:      "6bbfcaa770999ce13684f1fca5ad140b9b12f4c166113b158ea497822ad77bed"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    bin.install "bin/basisu"
  end

  test do
    system bin/"basisu", test_fixtures("test.png")
    assert_path_exists testpath/"test.ktx2"
  end
end
