class LibvirtPython < Formula
  desc "Libvirt virtualization API python binding"
  homepage "https://www.libvirt.org/"
  url "https://download.libvirt.org/python/libvirt_python-12.10.0.tar.gz"
  sha256 "a9ba640a820cc13ec76c6136375e15db624dbf9980acb45a823f05a7a9fb15f3"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url "https://download.libvirt.org/python/"
    regex(/href=.*?libvirt[_-]python[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c382826f9c7ffedc21edffe8565920476a952ae469b16026b59716157abaf99f"
    sha256 cellar: :any, arm64_golden_gate: "56283cd2e200d498a453d9057be96288329d086a226241689a6e7e87924042aa"
    sha256 cellar: :any, arm64_tahoe:       "e30cd3c7040660855905b5e0ab45ee97625a32edb2d43a00105d5431c49dafa5"
    sha256 cellar: :any, arm64_sequoia:     "40cd98d3c0177c0bee2edbed953ed97044d96f5a7661948ab9b465c1d8af6573"
    sha256 cellar: :any, arm64_linux:       "98d3502edff39d7a854f6c35785fa4661c68fc49e439762c7f505aa8b59676aa"
    sha256 cellar: :any, x86_64_linux:      "dacfdd30e3049872ccbb2b8089d907c9e52d5a8c55faa376d3ada71cc3ada01c"
  end

  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.14" => [:build, :test]
  depends_on "python@3.15" => [:build, :test]
  depends_on "libvirt"

  deny_network_access!

  def install
    python3_interpreters.each do |python|
      system python, "-m", "pip", "install", *std_pip_args, "."
    end
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      import libvirt

      with libvirt.open('test:///default') as conn:
        if libvirt.virGetLastError() is not None:
          raise SystemError("Failed to open a test connection")
    PYTHON

    python3_interpreters.each do |python|
      system python, "test.py"
    end
  end
end
