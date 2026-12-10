class Lit < Formula
  desc "Portable tool for LLVM- and Clang-style test suites"
  homepage "https://llvm.org"
  url "https://files.pythonhosted.org/packages/7a/5c/b4615f7a73e941b991ed36be2173548ad1b5df16f64efa40bc7b6c046010/lit-23.1.7.tar.gz"
  sha256 "05a631e3b5adb1a382847316d5b8ace013913cb07d7d9df6fc216e3ad126ea36"
  license "Apache-2.0" => { with: "LLVM-exception" }

  bottle do
    manifest_sha256 "cb4a79d49d4d7b15af29e9f3d0a4c29f51706cbcb4015795476d54da13e6444d"
    sha256 cellar: :any_skip_relocation, all: "dccb6b6283ce83afa2ea2ff25ef0b6dccf1449e5b1a41235ebfab15fc9a4d5fb"
  end

  depends_on "python-setuptools" => :build
  depends_on "llvm" => :test
  depends_on "python@3.15"

  conflicts_with "luvit", because: "both install `lit` binaries"

  deny_network_access!

  def install
    system python3, "-m", "pip", "install", *std_pip_args, "."

    # Install symlinks so that `import lit` works with multiple versions of Python
    python_versions = Formula.names
                             .select { |name| name.start_with? "python@" }
                             .map { |py| py.delete_prefix("python@") }
                             .reject { |xy| xy == Language::Python.major_minor_version(python3) }
    site_packages = Language::Python.site_packages(python3).delete_prefix("lib/")
    python_versions.each do |xy|
      (lib/"python#{xy}/site-packages").install_symlink (lib/site_packages).children
    end
  end

  test do
    ENV.prepend_path "PATH", formula_opt_bin("llvm")

    (testpath/"example.c").write <<~C
      // RUN: cc %s -o %t
      // RUN: %t | FileCheck %s
      // CHECK: hello world
      #include <stdio.h>

      int main() {
        printf("hello world");
        return 0;
      }
    C

    (testpath/"lit.site.cfg.py").write <<~PYTHON
      import lit.formats

      config.name = "Example"
      config.test_format = lit.formats.ShTest()

      config.suffixes = ['.c']
    PYTHON

    system bin/"lit", "-v", "."

    if OS.mac?
      ENV.prepend_path "PYTHONPATH", prefix/Language::Python.site_packages(python3)
    else
      ENV.prepend_path "PATH", dep("python").opt_bin
    end
    system python3, "-c", "import lit"
  end
end
