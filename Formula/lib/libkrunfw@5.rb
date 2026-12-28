class LibkrunfwAT5 < Formula
  include Language::Python::Virtualenv

  desc "Dynamic library bundling the guest payload consumed by libkrun"
  homepage "https://github.com/libkrun/libkrunfw"
  url "https://github.com/libkrun/libkrunfw/archive/refs/tags/v5.6.5.tar.gz"
  sha256 "b1ba766982d507bce7036b25abe7382aac156b9b914f63737f3e0c8884f9610f"
  license all_of: ["LGPL-2.1-only", "GPL-2.0-only"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(5(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3e7952085b0450752ac57443716eba4ab96fa90e2759e115c4e89038f80307e0"
    sha256 cellar: :any, arm64_golden_gate: "70594ffc8205de5be76200a0af29a62ac72188e2e41dcf025d314456cf9d5236"
    sha256 cellar: :any, arm64_tahoe:       "41dad3a7797ffc60ab33ead142fb5b0d73f6fad4f98f1cae82600d5cb425509d"
    sha256 cellar: :any, arm64_sequoia:     "b44e22d8134392dc94c6eec1497b40e36daad8d9edee26e7ccec505a46f5dcfc"
    sha256 cellar: :any, arm64_linux:       "ca0d2760149b3d4289f15dd84bc4ae0bec849220dc3c91e9f78daf9eb44337a2"
    sha256 cellar: :any, x86_64_linux:      "e865c5812dba573e02cde4a9f031fceff08617d4ef19c9baa063f62a1c02b2f5"
  end

  keg_only :versioned_formula

  depends_on "python@3.15" => :build
  depends_on "xz" => :build

  uses_from_macos "bc" => :build
  uses_from_macos "bison" => :build
  uses_from_macos "cpio" => :build
  uses_from_macos "flex" => :build

  on_macos do
    depends_on "gnu-sed" => :build
    depends_on "gnu-tar" => :build
    depends_on "libelf" => :build
    depends_on "lld" => :build
    depends_on "llvm" => :build
    depends_on "make" => :build

    fails_with :clang
  end

  on_linux do
    depends_on "elfutils" => :build
  end

  resource "kernel" do
    url "https://github.com/libkrun/linux/archive/refs/tags/v5.6.5-6.12.115.tar.gz", using: :nounzip
    sha256 "a8c515bfc34b10c022e636c9c6d06c3d1a23af42f6ae24647493342cee338cf1"

    livecheck do
      url "https://raw.githubusercontent.com/libkrun/libkrunfw/refs/tags/v#{LATEST_VERSION}/Makefile"
      regex(/^KERNEL_VERSION\s*=\s*(\d+(:?\.\d+)+)$/i)
      strategy :page_match do |page, regex|
        full_version = page.match(/^FULL_VERSION\s*=\s*(\d+(:?\.\d+)+)$/i)[1]
        page.scan(regex).map do |match|
          "#{full_version}-#{match.first}"
        end
      end
    end
  end

  resource "pyelftools" do
    url "https://files.pythonhosted.org/packages/a3/11/767522582afab1b884d277de0e6e011640cb9d7292a38694b4b1a1df1ae8/pyelftools-0.33.tar.gz"
    sha256 "660d82dcbeb8e83d1702bd97f223f761625da06111c0cc988eac6b8ab0c1b61f"
  end

  # For Python
  allow_network_access! :build

  def install
    kernel_version = resource("kernel").version
    kernel_sources = "linux-v#{kernel_version}"
    kernel_binary = if Hardware::CPU.arm64?
      "#{kernel_sources}/arch/arm64/boot/Image"
    else
      "#{kernel_sources}/vmlinux"
    end
    resource("kernel").stage buildpath/"tarballs"
    # Use the kernel resource instead of a git clone
    inreplace "Makefile", /^\tgit clone .*$/, <<~MAKE.gsub(/^/, "\t").chomp
      mkdir $(KERNEL_SOURCES)
      tar xf tarballs/linux-#{kernel_version}.tar.gz --strip-components=1 -C $(KERNEL_SOURCES)
    MAKE

    make_args = []
    make_args << "MACOS_BUILDER=native" if OS.mac?

    original_path = ENV["PATH"]

    kernel_make_args = []
    if OS.mac?
      # We bypass the Homebrew compiler shims by putting the desired
      # toolchain first on `PATH` (the upstream makefile passes it into kbuild).
      ENV.prepend_path "PATH", formula_opt_bin("lld")
      ENV.prepend_path "PATH", formula_opt_bin("llvm")
      # The kernel build also needs GNU sed, GNU tar, and GNU make.
      %w[gnu-sed gnu-tar make].each do |name|
        ENV.prepend_path "PATH", formula_opt_libexec(name)/"gnubin"
      end
    elsif OS.linux?
      # Remove the shims from `PATH` so that kbuild uses the system toolchain.
      ENV.remove "PATH", Superenv.shims_path
      # One side effect of bypassing the shims is that we need to help kbuild
      # find and use elfutils.
      kernel_make_args += [
        "HOSTCFLAGS=-I#{formula_opt_include("elfutils")}",
        "HOSTLDFLAGS=-L#{formula_opt_lib("elfutils")} -Wl,-rpath,#{formula_opt_lib("elfutils")}",
      ]
    end

    system "make", kernel_binary, *make_args, *kernel_make_args
    touch kernel_binary

    # Restore PATH after kernel build-specific overrides
    ENV["PATH"] = original_path

    venv = virtualenv_create(buildpath/"venv", python3)
    venv.pip_install resource("pyelftools")
    ENV.prepend_path "PATH", venv.root/"bin"

    system "make", *make_args

    # Install to `lib` subdir instead of upstream default `lib64`
    install_args = ["PREFIX=#{prefix}"]
    install_args << "LIBDIR_Linux=lib" if OS.linux?
    system "make", "install", *install_args, *make_args
  end

  test do
    (testpath/"test.c").write <<~'C'
      #include <dlfcn.h>
      #include <stdio.h>
      #include <stdlib.h>

      int main(int argc, char** argv) {
        void *handle = dlopen(argv[1], RTLD_LAZY);
        if (!handle) {
          fprintf(stderr, "dlopen: %s\n", dlerror());
          return 1;
        }
        void *sym = dlsym(handle, "krunfw_get_kernel");
        if (!sym) {
          fprintf(stderr, "dlsym: %s\n", dlerror());
          dlclose(handle);
          return 1;
        }
        printf("krunfw_get_kernel found at %p\n", sym);
        dlclose(handle);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test"
    system "./test", lib/shared_library("libkrunfw")
  end
end
