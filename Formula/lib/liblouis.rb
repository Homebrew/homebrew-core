class Liblouis < Formula
  desc "Open-source braille translator and back-translator"
  homepage "https://liblouis.io"
  url "https://github.com/liblouis/liblouis/releases/download/v3.40.0/liblouis-3.40.0.tar.gz"
  sha256 "0527738de38be935dca6e9e0031d4700a07cb4ccf6e078939f330268bd482231"
  license all_of: ["GPL-3.0-or-later", "LGPL-2.1-or-later"]

  bottle do
    manifest_sha256 "002f70721d7b16747ce57da29479a4d0d25ecc8555148e9021225cd15c1a7a98"
    sha256 arm64_golden_gate: "74b4c76c1531bd25e392b93297dcaad6cf9c3b3c60e0c7c384a1c20b9b503704"
    sha256 arm64_tahoe:       "d5b9ab117e98d25ee4001326b9c5eaaafd1b990d976001e7554a4e681a8f6fc4"
    sha256 arm64_sequoia:     "b27c80f0c5568daf7c2025776cc0af58d77ed6ea5a209408870921bade5852fc"
    sha256 arm64_linux:       "d025eb933f3ecb0460abe5f8e53c6fb6dfb80b8d90c4e0532d1b1aa331b112a6"
    sha256 x86_64_linux:      "8040b6e97ef52bf4a24d98c3c4202a9c39f4f7a44e5fbeb1cecf921028bd3b14"
  end

  head do
    url "https://github.com/liblouis/liblouis.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "help2man" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  uses_from_macos "m4"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "check"
    system "make", "install"
    system python3, "-m", "pip", "install", *std_pip_args, "./python"
    (prefix/"tools").install bin/"lou_maketable", bin/"lou_maketable.d"
  end

  test do
    assert_equal "⠼⠙⠃", pipe_output("#{bin}/lou_translate unicode.dis,en-us-g2.ctb", "42")

    (testpath/"test.py").write <<~PYTHON
      import louis
      print(louis.translateString(["unicode.dis", "en-us-g2.ctb"], "42"))
    PYTHON
    assert_equal "⠼⠙⠃", shell_output("#{python3} test.py").chomp
  end
end
