class Lit < Formula
  desc "Portable tool for LLVM- and Clang-style test suites"
  homepage "https://llvm.org"
  url "https://files.pythonhosted.org/packages/ee/fa/454e3ed2547f23201c0fdac892d9a65f4599e13ecf8bea2807732f7540ee/lit-23.1.8.tar.gz"
  sha256 "4cb9d28d25faf126725220b32fb2a80a308e9c75851f230ad13640caf4026304"
  license "Apache-2.0" => { with: "LLVM-exception" }

  bottle do
    manifest_sha256 "12ed83cf5ecc49713e9c2f47ca8d4d6f363cead9dca425cb174c2811f5618f8c"
    sha256 cellar: :any_skip_relocation, all: "b292da60bfde1f8c1b1fa4f95b9f094dd0c023d372b368389129bfdb3872ca9c"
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
