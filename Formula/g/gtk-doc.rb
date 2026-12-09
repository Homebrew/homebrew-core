class GtkDoc < Formula
  include Language::Python::Virtualenv

  desc "GTK+ documentation tool"
  homepage "https://gitlab.gnome.org/GNOME/gtk-doc"
  url "https://download.gnome.org/sources/gtk-doc/1.37/gtk-doc-1.37.1.tar.xz"
  sha256 "2dfab35ba4568b979590af2a7694714ed964bffff0ae0e22a1b64e8d73ddbae0"
  license "GPL-2.0-or-later"
  compatibility_version 1

  # We use a common regex because gtk-doc doesn't use GNOME's
  # "even-numbered minor is stable" version scheme.
  livecheck do
    url :stable
    regex(/gtk-doc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "93106c6a41f751cc92005e4a416fd867b8cd49fc379a2500238797962382ad06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6863b7077f689bc75e6c37ea7a9dc5e5fd660cad4a1bde7be37c6df6779439d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7846bac6c284abdd01a7f0ba1b6a4b79f3f08629259034d78977dd447b97aca2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4aeadf8dea3bc567c86812b01b8ba2153a6e86c8b8e4c2df330f8d6cff80dad8"
    sha256 cellar: :any,                 arm64_linux:       "529ad78b63b3023611e887c97f78929a6225ca25a06f8b06a42d7348fbd81de2"
    sha256 cellar: :any,                 x86_64_linux:      "7df86f5643b6c6e2c66e3fe4c5458ee2b9c0da1fbc99b8390fe1daea35557feb"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "docbook"
  depends_on "docbook-xsl"
  depends_on "python@3.15"

  uses_from_macos "libxml2", since: :ventura
  uses_from_macos "libxslt"

  pypi_packages package_name:   "",
                extra_packages: %w[lxml pygments]

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/2e/42/3757a054edc6945e7934a1d8fff607eb8c105883f4ccdae5fc68e5dfab87/lxml-6.2.0.tar.gz"
    sha256 "07f185a5757e24bef8ebfe1eeeae4ea903f0a168b647f2b9bd1c88193ca0c412"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  allow_network_access! :build

  def install
    # To avoid recording pkg-config shims path
    ENV.prepend_path "PATH", formula_opt_bin("pkgconf")

    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources
    ENV.prepend_path "PATH", libexec/"bin"

    system "meson", "setup", "build", "-Dtests=false", "-Dyelp_manual=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system bin/"gtkdoc-scan", "--module=test"
    system bin/"gtkdoc-mkdb", "--module=test"
  end
end
