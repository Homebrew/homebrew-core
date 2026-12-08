class Xapian < Formula
  desc "C++ search engine library"
  homepage "https://xapian.org/"
  url "https://oligarchy.co.uk/xapian/2.2.1/xapian-core-2.2.1.tar.xz"
  sha256 "3e8bc925832ebb89e06dfb7f90af2be9ae08fe7c9e3f82601ddb9170557687f6"
  license "GPL-2.0-or-later"
  version_scheme 1
  compatibility_version 1

  livecheck do
    url "https://xapian.org/download"
    regex(/href=.*?xapian-core[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "8d3dd9354825659022dd59f2b00f4a4112854df06776b8e78fc9034ea2cf1c26"
    sha256 cellar: :any, arm64_golden_gate: "8ed33ee037a31f3834b6ebcddb508110c62d8e6cfac6035179cc8e6a655586e6"
    sha256 cellar: :any, arm64_tahoe:       "b2cb9fbe18bf76b1d3c9674e77b4b1ea2f80c2080f39ec84ff96a3672bbbb93f"
    sha256 cellar: :any, arm64_sequoia:     "7f37f70bffc598a297a8c1c337cd646c84dc9b2f4af3bc3f33bb62dbb5428170"
    sha256 cellar: :any, arm64_linux:       "31e07d28ca600b7de15f229b3253e6748ab2faaf8399325a4eefd693a6d2157e"
    sha256 cellar: :any, x86_64_linux:      "1652bf6a3e0cd18fc22e3e0548636e16ca435645892ada76c6c2ec9960dc905b"
  end

  depends_on "python@3.15" => [:build, :test]
  depends_on "sphinx-doc" => :build

  on_linux do
    depends_on "util-linux"
    depends_on "zlib-ng-compat"
  end

  skip_clean :la

  resource "bindings" do
    url "https://oligarchy.co.uk/xapian/2.2.1/xapian-bindings-2.2.1.tar.xz"
    sha256 "89204205cb711b0b2ed53955ffc6b46c646c1a449c4da93abc1d4bbb9ae2e93a"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def install
    odie "bindings resource needs to be updated" if version != resource("bindings").version

    ENV["PYTHON"] = python3
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make", "install"

    resource("bindings").stage do
      ENV["XAPIAN_CONFIG"] = bin/"xapian-config"
      ENV.delete "PYTHONDONTWRITEBYTECODE" # makefile relies on install .pyc files

      site_packages = Language::Python.site_packages(python3)
      ENV.prepend_create_path "PYTHON3_LIB", prefix/site_packages

      ENV.append_path "PYTHONPATH", formula_opt_libexec("sphinx-doc")/site_packages
      ENV.append_path "PYTHONPATH", formula_opt_libexec("sphinx-doc")/"vendor"/site_packages

      system "./configure", *std_configure_args, "--disable-silent-rules", "--with-python3"
      system "make", "install"
    end
  end

  test do
    system bin/"xapian-config", "--libs"
    system python3, "-c", "import xapian"
  end
end
