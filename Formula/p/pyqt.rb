class Pyqt < Formula
  desc "Python bindings for v6 of Qt"
  homepage "https://www.riverbankcomputing.com/software/pyqt/intro"
  url "https://files.pythonhosted.org/packages/7d/3a/3292d889d083f3edc9604d1a3d9c9b8d418239657c81eb93d55922cc0ae3/pyqt6-6.12.2.tar.gz"
  sha256 "204397b3bdb604f675f196701136891aad757484945b76a69d6545819d07c903"
  license "GPL-3.0-only"
  compatibility_version 1

  bottle do
    manifest_sha256 "7a0ffbc3b267fd4726206b6decffe0c7ba65579552644fa48b3e5695972d6203"
    sha256 cellar: :any, arm64_golden_gate: "9e626cf5fd9cad2410d58867c679f8d6a204cf748aaaf8a58dec3a65eb36de4b"
    sha256 cellar: :any, arm64_tahoe:       "5319ef47c9648093c3bc5fad8cc0653372ea497398ca8d6bedc58ea7ae0cf33a"
    sha256 cellar: :any, arm64_sequoia:     "52f037779e20e84df0e76fc892803fdd3aebb5b1ff72955fbf7defd21a227bbe"
    sha256 cellar: :any, arm64_linux:       "1c0b210e9d8cc58410a1a3daaa1e69ce9398c62a8fa899db7b6b989120c050cb"
    sha256 cellar: :any, x86_64_linux:      "80bfa784c83d57b4945418bf7edaaced9b1f647585718ec209192fef11c42ddc"
  end

  depends_on "pyqt-builder" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15"
  depends_on "qt3d"
  depends_on "qtbase"
  depends_on "qtcharts"
  depends_on "qtconnectivity"
  depends_on "qtdatavis3d"
  depends_on "qtdeclarative"
  depends_on "qtmultimedia"
  depends_on "qtnetworkauth"
  depends_on "qtpositioning"
  depends_on "qtquick3d"
  depends_on "qtremoteobjects"
  depends_on "qtscxml"
  depends_on "qtsensors"
  depends_on "qtserialport"
  depends_on "qtspeech"
  depends_on "qtsvg"
  depends_on "qttools"
  depends_on "qtwebchannel"
  depends_on "qtwebsockets"

  on_macos do
    depends_on "qtshadertools"
  end

  on_system :linux, macos: :sonoma_or_newer do
    depends_on "qtwebengine"
  end

  pypi_packages exclude_packages: %w[pyqt6-3d-qt6 pyqt6-charts-qt6
                                     pyqt6-datavisualization-qt6 pyqt6-networkauth-qt6
                                     pyqt6-webengine-qt6 pyqt6-qt6],
                extra_packages:   %w[pyqt6-3d pyqt6-charts pyqt6-datavisualization
                                     pyqt6-networkauth pyqt6-webengine]

  # extra components
  resource "pyqt6-3d" do
    url "https://files.pythonhosted.org/packages/2a/5a/019661ce285b1c8c77475d8032d58e5a4fc02e6768a4b1a77a1bb023e6b1/pyqt6_3d-6.12.1.tar.gz"
    sha256 "a108137f846cad90a3cc8ffd0908e73aa3eefc08f3ad0e257391799bbce1fa88"
  end

  resource "pyqt6-charts" do
    url "https://files.pythonhosted.org/packages/91/69/be4c6ac8bc3e0d6700535291623ec846ef8c2f13710b22cd75bd9a3fe0a3/pyqt6_charts-6.12.1.tar.gz"
    sha256 "ec36de59ef4806d6140ed2f7670c8d769f8cedf88bbcda911753c3accae05216"
  end

  resource "pyqt6-datavisualization" do
    url "https://files.pythonhosted.org/packages/b0/97/45736d791c3b6607fd061018a3d59b7889f1b4454becf2f7aa6a1389dee5/pyqt6_datavisualization-6.12.1.tar.gz"
    sha256 "7f8d449ed9877081f636cc4c4e4c15554c8a08bccd00e47e85c5da3524ca0f00"
  end

  resource "pyqt6-networkauth" do
    url "https://files.pythonhosted.org/packages/f1/72/7aa765a7013c7e2c230b2d49d2364dedadf3fb86cc9f2480fd2e764c0d33/pyqt6_networkauth-6.12.1.tar.gz"
    sha256 "a96a227f933a80ef02c5ac029b3955d1f01c3a222059d4390d32e96aa6200262"
  end

  resource "pyqt6-sip" do
    url "https://files.pythonhosted.org/packages/b3/7d/a0793b5d2c3554f2b746c8d48af9eefe8fcb97ed5f6c77f9aa66073eb601/pyqt6_sip-13.13.2.tar.gz"
    sha256 "a71f0dee08c8a89399bb7c1573de04a54a8c72eeef14cc21385b8a3c11976efa"
  end

  resource "pyqt6-webengine" do
    url "https://files.pythonhosted.org/packages/9b/e3/f527f46fdbdaac9c3e4947e7426552f16ad0a1f53b1417176198b296c72c/pyqt6_webengine-6.140.1.tar.gz"
    sha256 "7e8b228d2f35806b50135b8fdc7572f3deea09263d2fe878d2fcae8c47c30f72"
  end

  deny_network_access!

  def webengine_supported?
    on_sonoma :or_newer do
      return true
    end
    on_linux do
      return true
    end
    false
  end

  def install
    # HACK: there is no option to set the plugindir
    inreplace "project.py", "builder.qt_configuration['QT_INSTALL_PLUGINS']", "'#{share}/qt/plugins'"

    sip_install = formula_opt_libexec("pyqt-builder")/"bin/sip-install"
    site_packages = prefix/Language::Python.site_packages(python3)
    args = %W[
      --target-dir #{site_packages}
      --scripts-dir #{bin}
      --confirm-license
    ]
    system sip_install, *args

    resource("pyqt6-sip").stage do
      system python3, "-m", "pip", "install", *std_pip_args, "."
    end

    resources.each do |r|
      next if r.name == "pyqt6-sip"
      # Don't build WebEngineCore bindings on macOS if the SDK is too old to have built qtwebengine in qt.
      next if r.name == "pyqt6-webengine" && !webengine_supported?

      r.stage do
        inreplace "pyproject.toml", "[tool.sip.project]", <<~TOML
          [tool.sip.project]
          sip-include-dirs = ["#{site_packages}/PyQt#{version.major}/bindings"]
        TOML
        system sip_install, "--target-dir", site_packages, "--verbose"
      end
    end
  end

  test do
    system bin/"pyuic#{version.major}", "-V"
    system bin/"pylupdate#{version.major}", "-V"

    system python3, "-c", "import PyQt#{version.major}"
    pyqt_modules = %w[
      3DAnimation
      3DCore
      3DExtras
      3DInput
      3DLogic
      3DRender
      Gui
      Multimedia
      Network
      NetworkAuth
      Positioning
      Quick
      Svg
      Widgets
      Xml
    ]
    # Don't test WebEngineCore bindings on macOS if the SDK is too old to have built qtwebengine in qt.
    pyqt_modules << "WebEngineCore" if webengine_supported?
    pyqt_modules.each { |mod| system python3, "-c", "import PyQt#{version.major}.Qt#{mod}" }

    # Make sure plugin is installed as it currently gets skipped on wheel build,  e.g. `pip install`
    assert_path_exists share/"qt/plugins/designer"/shared_library("libpyqt#{version.major}")
  end
end
