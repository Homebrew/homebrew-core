class Aflxx < Formula
  desc "American Fuzzy Lop++"
  homepage "https://aflplus.plus/"
  url "https://github.com/AFLplusplus/AFLplusplus/archive/refs/tags/v5.05c.tar.gz"
  version "5.05c"
  sha256 "fb540b77a0d12eec494f8e88203dd583c5dc5f2bc12c3d98beb5986c5a6e2bfb"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+c)$/i)
  end

  bottle do
    manifest_sha256 "a5e7cc4e9bcf5de3863c2e14f06244e26671a0584e0a1ad895c1c4fd79a78d3c"
    sha256 arm64_golden_gate: "0f362e0f640751a013623309db56685cb2ff05767fb9ee68b1fd35b305a95f05"
    sha256 arm64_tahoe:       "9253ded563412b208f06ca2674a6b6cd8acc53760ba0ddb7eb5dfa4f327347e2"
    sha256 arm64_sequoia:     "dbd55ef517d541ff6696376ca8415bf5b9bb8167fef2247872a077a31adfa20a"
    sha256 arm64_linux:       "111fdac3b26c346b02b75e9ce970d7444ce33c67acfca7258ed64bf0eab7b6f8"
    sha256 x86_64_linux:      "fb129ca569806ac7366d160fcbd8fb8a96bf9c64a3277f3f2113d71ae12ec486"
  end

  depends_on "coreutils" => :build
  depends_on "lld"
  depends_on "llvm"
  depends_on "python@3.15"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # The Makefile will insist on compiling with LLVM clang even without this.
  fails_with :clang
  fails_with :gcc

  deny_network_access!

  def install
    ENV.prepend_path "PATH", formula_opt_libexec("coreutils")/"gnubin"

    if OS.mac?
      # Disable the in-build test runs as they require modifying system settings as root.
      inreplace ["GNUmakefile", "GNUmakefile.llvm"] do |f|
        f.gsub! "all_done: test_build", "all_done:"
        f.gsub! " test_build all_done", " all_done"
      end
    end

    llvm = Formula["llvm"]
    make_args = %W[
      PREFIX=#{prefix}
      CC=clang
      CXX=clang++
      LLVM_BINDIR=#{llvm.opt_bin}
      LLVM_LIBDIR=#{llvm.opt_lib}
    ]

    system "make", "source-only", *make_args
    system "make", "install", *make_args
    return unless llvm.keg_only?

    bin.env_script_all_files libexec, PATH: "#{llvm.opt_bin}:${PATH}"
  end

  test do
    cpp_file = testpath/"main.cpp"
    cpp_file.write <<~CPP
      #include <iostream>

      int main() {
        std::cout << "Hello, world!";
      }
    CPP

    system bin/"afl-c++", "-g", cpp_file, "-o", "test"
    assert_equal "Hello, world!", shell_output("./test")
  end
end
