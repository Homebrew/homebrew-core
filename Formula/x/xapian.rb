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
    manifest_sha256 "abe0449dbac62b65f4af0122990c516416aacd3bb1c1322c2a0eb92fc3ff2139"
    sha256 cellar: :any, arm64_golden_gate: "2106b04d4db64f007b1512d19cbd3dcc2a085782a37e5c25bf19e4527d306dbc"
    sha256 cellar: :any, arm64_tahoe:       "fef2148a28c022fa002aad6f5570114e8b048def29b67bc4a68aad1b64d10698"
    sha256 cellar: :any, arm64_sequoia:     "81b67092b90d0edaf61e3d789b5914b0eb3ec9fd1e60e26026d1fb72d4b881f3"
    sha256 cellar: :any, arm64_linux:       "002bc4c23ffb10297a60a93bbccbeb9ae5897ecd6b8fc1a6b161903719e40a93"
    sha256 cellar: :any, x86_64_linux:      "68dda1fbbab07f26a5a9259bf56ee8f05513b14d500d69ac0e1552c390d9ffa4"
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
