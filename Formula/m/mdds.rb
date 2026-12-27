class Mdds < Formula
  desc "Multi-dimensional data structure and indexing algorithm"
  homepage "https://gitlab.com/mdds/mdds"
  url "https://gitlab.com/api/v4/projects/mdds%2Fmdds/packages/generic/source/4.1.0/mdds-4.1.0.tar.bz2"
  sha256 "37fbacc8f824e5a18db6d4e1075067f5b15d197c772a56598b3e5b961632c532"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "4ed5f4572b8350027509b63722a41b17643b8a94054b88e6698ebfeec3649138"
    sha256 cellar: :any_skip_relocation, all: "1785f8f77a97afb4021e0118218b8eef9dd5e5681654f054a69abe99197c6e84"
  end

  head do
    url "https://gitlab.com/mdds/mdds.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "boost" => :no_linkage

  deny_network_access!

  def install
    args = ["--disable-openmp"] if OS.mac?
    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <mdds/flat_segment_tree.hpp>
      int main() {
        mdds::flat_segment_tree<unsigned, unsigned> fst(0, 4, 8);
      }
    CPP
    system ENV.cxx, "test.cpp", "-o", "test",
                    "-std=c++20",
                    "-I#{include.children.first}"
    system "./test"
  end
end
