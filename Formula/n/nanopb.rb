class Nanopb < Formula
  include Language::Python::Shebang
  include Language::Python::Virtualenv

  desc "C library for encoding and decoding Protocol Buffer messages"
  homepage "https://jpa.kapsi.fi/nanopb/docs/index.html"
  url "https://jpa.kapsi.fi/nanopb/download/nanopb-0.4.9.3.tar.gz"
  sha256 "3dcfe9e47b7ae5f5e567ca8df7a5d1c8e43996898ad20c7ef9f61c4054b2d250"
  license "Zlib"
  revision 1
  compatibility_version 1
  head "https://github.com/nanopb/nanopb.git", branch: "master"

  livecheck do
    url "https://jpa.kapsi.fi/nanopb/download/"
    regex(/href=.*?nanopb[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "be9378df0396e3936b65b806fdcea13e52cfc5239ab792353366a6006d507360"
    sha256 cellar: :any, arm64_golden_gate: "023744615117a904fe820a9de1db8b006570a5f02645892fe2206521dfebe718"
    sha256 cellar: :any, arm64_tahoe:       "94f72935b1b17ce0c4140b05b88e6472d159af56a73590b398faf13b7d8c0793"
    sha256 cellar: :any, arm64_sequoia:     "108cb1b04700dccc5ba6fb13f800c0b069f400794969833e7e10bf2e9d895972"
    sha256 cellar: :any, arm64_linux:       "c3757adcea44e982e23092b6c4f270ab386362533eebb81d387dcbd4b15cc883"
    sha256 cellar: :any, x86_64_linux:      "a529fe168e59835e76dab200cdaf7dfb9ab94d7c9b6ce843d839dc65bd43c8a1"
  end

  depends_on "cmake" => :build
  depends_on "protobuf" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name: "nanopb", extra_packages: "protobuf"

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/09/7c/fce343fae4aba7b09f027d29c98eb005dc464f7ba12eb3b6b43187c3a178/protobuf-7.37.1.tar.gz"
    sha256 "31850dc4fd9169be656bcf8f02821cf58f952e50470e5d528490e07d0cdf6019"
  end

  allow_network_access! :build

  def install
    ENV.append_to_cflags "-DPB_ENABLE_MALLOC=1"
    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources

    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-Dnanopb_PYTHON_INSTDIR_OVERRIDE=#{venv.site_packages}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    rewrite_shebang python_shebang_rewrite_info(venv.root/"bin/python"), *bin.children
  end

  test do
    (testpath/"test.proto").write <<~PROTO
      syntax = "proto2";

      message Test {
        required string test_field = 1;
      }
    PROTO

    system formula_opt_bin("protobuf")/"protoc", "--nanopb_out=.", "test.proto"
    assert_match "Test", (testpath/"test.pb.c").read
    assert_match "Test", (testpath/"test.pb.h").read
  end
end
