class Genders < Formula
  desc "Static cluster configuration database for cluster management"
  homepage "https://github.com/chaos/genders"
  url "https://github.com/chaos/genders/archive/refs/tags/genders-1-32-1.tar.gz"
  version "1.32.1"
  sha256 "0dc186ec8fd01ec10b5e171d8b8ef632a56d17c135baee2570c0a3c0ffd9d64d"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^genders[._-]v?(\d+(?:[.-]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.map { |tag| tag[regex, 1]&.tr("-", ".") }
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    rebuild 1
    manifest_sha256 "8b966a4e1558fb5dc430a971fadf22e41ca63232af199980cca830e68ea92b61"
    sha256 cellar: :any, arm64_golden_gate: "0baec8752137a02d238833ac827ef5f75eee78c0786177c89d57a2cde837a961"
    sha256 cellar: :any, arm64_tahoe:       "ad68d7f840b0f1e018a785c20f0257fc5afc64105f62383175c9fa8bf66e912d"
    sha256 cellar: :any, arm64_sequoia:     "3b67771de68bba1905bc070d819c02f479ce1b0762d4e2da5f036ab4263f8691"
    sha256 cellar: :any, arm64_linux:       "1137b7b18b689dac38a30640fddd89d85556d29c7676e0d20a7b39ce6071a032"
    sha256 cellar: :any, x86_64_linux:      "4e69fd4cdc4c6af7022aeabd2ecc331b26986cfdd2c04f2ab248ce257d7f6b6a"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "perl" => :build

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-big_sur.diff"
    type :unofficial
  end

  deny_network_access!

  def install
    ENV["PYTHON"] = python3
    ENV.append "CXXFLAGS", "-std=c++14"

    args = %w[
      --without-java-extensions
      --without-python-extensions
    ]
    args << "--with-perl-vendor-arch" if OS.linux?
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"

    # Handle Python extension separately due to Homebrew's directory layout
    mv "src/extensions/python/genderssetup.py", "src/extensions/python/setup.py"
    system python3, "-m", "pip", "install", *std_pip_args, "./src/extensions/python"
  end

  test do
    (testpath/"cluster").write <<~EOS
      # slc cluster genders file
      slci,slcj,slc[0-15]  eth2=e%n,cluster=slc,all
      slci                 passwdhost
      slci,slcj            management
      slc[1-15]            compute
    EOS
    assert_match "0 parse errors discovered", shell_output("#{bin}/nodeattr -f cluster -k 2>&1")

    system python3, "-c", <<~PYTHON
      from genders import Genders
      assert ['slci', 'slcj'] == Genders('cluster').getnodes('management')
    PYTHON
  end
end
