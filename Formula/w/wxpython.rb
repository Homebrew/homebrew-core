class Wxpython < Formula
  desc "Python bindings for wxWidgets"
  homepage "https://www.wxpython.org/"
  url "https://files.pythonhosted.org/packages/1d/2c/d37d8283387cf3a288300b7c5e2e84e754e4c6a91b6ff221591b5497baac/wxpython-4.4.0.tar.gz"
  sha256 "0495b4b2cbcf575c3e623ad8953118521a8df7a4e277111055936a331b0a5983"
  license "LGPL-2.0-or-later" => { with: "WxWindows-exception-3.1" }
  compatibility_version 1

  bottle do
    manifest_sha256 "e4552ae796eac0a07a849e5164e3ea22a7fc2b0b091cc5b0918690e334b16ffd"
    sha256 cellar: :any, arm64_golden_gate: "a453f53b06fa495bb9f67b7da1f2cf02ea564f0c3bff8560956f02d4723e7d12"
    sha256 cellar: :any, arm64_tahoe:       "cd7a0e85be69cc8017e8c9fe198c836e17932e1463ccac8eaabf0404402d901b"
    sha256 cellar: :any, arm64_sequoia:     "d3863878461beddde0ca835f53028022895e28ee7a7d6934d40d8d5c9f9be53a"
    sha256               arm64_linux:       "fa4a22c1b9ce831b76a6031c01c6b8c0dcf262c13741a068f721c94bb83e0014"
    sha256               x86_64_linux:      "6a4bf848112a7af5b9eaa4a3cfae95c29f1068541d90d6d3576e14d20c165934"
  end

  depends_on "cython" => :build
  depends_on "doxygen" => :build
  depends_on "python-setuptools" => :build
  depends_on "sip" => :build
  depends_on "numpy"
  depends_on "pillow"
  depends_on "python@3.15"
  depends_on "wxwidgets"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "gtk+3"
  end

  pypi_packages exclude_packages: %w[numpy pillow]

  # Upstream pins Doxygen 1.9.1, which keeps `constexpr` in the XML type; ours is newer
  # and reports it as an attribute, so `constexpr` members get a setter and fail to build.
  patch :DATA

  deny_network_access!

  def install
    wxwidgets = dep("wxwidgets").to_formula
    wx_config = wxwidgets.opt_bin/"wx-config-#{wxwidgets.version.major_minor}"
    ENV["WX_CONFIG"] = wx_config.to_s

    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages(python3)
    ENV.cxx11
    ENV["DOXYGEN"] = formula_opt_bin("doxygen")/"doxygen"
    system python3, "-u", "build_wxpy.py", "dox", "touch", "etg", "sip", "build_py",
                   "--release",
                   "--use_syswx",
                   "--prefix=#{prefix}",
                   "--jobs=#{ENV.make_jobs}",
                   "--verbose",
                   "--nodoc"
    system python3, "-m", "pip", "install", "--config-settings=--build-option=--skip-build", *std_pip_args, "."
  end

  test do
    output = shell_output("#{python3} -c 'import wx ; print(wx.__version__)'")
    assert_match version.to_s, output
  end
end

__END__
diff --git a/etgtools/extractors.py b/etgtools/extractors.py
index 5c3b1d4..b6e9b2d 100644
--- a/etgtools/extractors.py
+++ b/etgtools/extractors.py
@@ -222,6 +222,8 @@ class VariableDef(BaseDef):
     def extract(self, element):
         super(VariableDef, self).extract(element)
         self.type = flattenNode(element.find('type'))
+        if element.get('constexpr') == 'yes' and not self.type.startswith('const'):
+            self.type = 'const ' + self.type
         self.definition = element.find('definition').text
         self.argsString = element.find('argsstring').text
 
