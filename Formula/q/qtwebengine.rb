class Qtwebengine < Formula
  include Language::Python::Virtualenv

  desc "Provides functionality for rendering regions of dynamic web content"
  homepage "https://www.qt.io/"
  url "https://download.qt.io/official_releases/qtwebengine/6.140/6.140.1/src/qtwebengine-everywhere-src-6.140.1.tar.xz"
  mirror "https://qt.mirror.constant.com/archive/qtwebengine/6.140/6.140.1/src/qtwebengine-everywhere-src-6.140.1.tar.xz"
  sha256 "41178e50c07c5c2d33e6852b7eca50a45124a492872fc0cad6ad056cb4e6f9d3"
  license all_of: [
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only", "GPL-3.0-only"] },
    { "GPL-3.0-only" => { with: "Qt-GPL-exception-1.0" } }, # qwebengine_convert_dict; QtWebEngineProcess
    "BSD-3-Clause", # *.cmake; main Chromium license

    # The following extra licenses are for Chromium's bundled libraries
    # https://doc.qt.io/qt-6/qtwebengine-licensing.html#third-party-licenses
    "Apache-2.0",        # Abseil; boringssl; Crashpad; FlatBuffers; libgav1; ...
    "blessing",          # sqlite
    "BSD-2-Clause",      # aom; cpuinfo; dav1d; libavif
    "LGPL-2.1-or-later", # ffmpeg; speech-dispatcher (Linux)
    "libpng-2.0",        # libpng (macOS)
    "MIT",               # Brotli; CityHash; FP16; fast_float; ...
    "MPL-1.1",           # hunspell
    "NCL",               # PFFFT
    "SGI-B-2.0",         # mesa_headers
    "SunPro",            # fdlibm
    "Zlib",              # zlib (macOS)
    :public_domain,      # sigslot; SPL-SQRT-FLOOR
  ]
  compatibility_version 1
  head "https://code.qt.io/qt/qtwebengine.git", branch: "dev"

  livecheck do
    url :head
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "635e4456aaefcba8a0d283799575b250ae6508755280e9ed844cbaeff35f9f8c"
    sha256 cellar: :any, arm64_golden_gate: "34947e3d66bef6a5868677347fa72733b6eacf5302059c82e49be21505d4af5e"
    sha256 cellar: :any, arm64_tahoe:       "120cd185c901cb314c8ab1b4dad33f653bd20231ff805e7204c59dd52a7cc6e7"
    sha256 cellar: :any, arm64_sequoia:     "75cb2f697b0ad360d3e2e7884a7ffece4f28d111194f9034c6b12df16d17ff71"
    sha256 cellar: :any, arm64_linux:       "f5ece2f1d7c3918e195b358d4b980a5c6b60d29dce75307e8359c98e83240cf0"
    sha256 cellar: :any, x86_64_linux:      "9c2cd7d215181167dfca96277d4f2827a8ed91a3d80fe533553d9366b01c44b6"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "ninja" => :build
  depends_on "node" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => :build
  depends_on "qttools" => :build

  depends_on "libpng"
  depends_on "qtbase"
  depends_on "qtdeclarative"
  depends_on "qtpositioning"
  depends_on "qtwebchannel"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "gperf" => :build

  uses_from_macos "krb5" # dlopen-ed in http_auth_gssapi_posix.cc

  on_macos do
    # Chromium needs Xcode 15.3+ and using LLVM Clang is not supported on macOS
    # See https://bugreports.qt.io/browse/QTBUG-130922
    depends_on xcode: ["15.3", :build] # for metal and xcodebuild
    depends_on "qttools"
  end

  on_linux do
    depends_on "libva" => :build
    depends_on "libxcursor" => :build
    depends_on "libxi" => :build
    depends_on "libxshmfence" => :build
    depends_on "pulseaudio" => :build
    depends_on "xorgproto" => :build

    depends_on "alsa-lib"
    depends_on "dbus"
    depends_on "expat"
    depends_on "fontconfig"
    depends_on "freetype"
    depends_on "harfbuzz"
    depends_on "icu4c@79"
    depends_on "jpeg-turbo"
    depends_on "libdrm"
    depends_on "libevent"
    depends_on "libglvnd"
    depends_on "libtiff"
    depends_on "libx11"
    depends_on "libxcb"
    depends_on "libxcomposite"
    depends_on "libxdamage"
    depends_on "libxext"
    depends_on "libxfixes"
    depends_on "libxkbcommon"
    depends_on "libxkbfile"
    depends_on "libxml2"
    depends_on "libxrandr"
    depends_on "libxslt"
    depends_on "libxtst"
    depends_on "little-cms2"
    depends_on "mesa"
    depends_on "minizip"
    depends_on "nspr"
    depends_on "nss"
    depends_on "openjpeg"
    depends_on "opus"
    depends_on "snappy"
    depends_on "systemd"
    depends_on "webp"
    depends_on "zlib-ng-compat"
  end

  # For build-only html5lib. Also adding flit-core to build webencodings
  pypi_packages package_name:   "",
                extra_packages: %w[flit-core html5lib]

  resource "flit-core" do
    url "https://files.pythonhosted.org/packages/d3/8b/0370578a456986d6995344967a479dd5c9d4e064681550c2a9594bb58b4a/flit_core-4.2.0.tar.gz"
    sha256 "84e4e4d8fdd45ba2613800a3ebc6834de26d47ec9746efc3719f94181137b460"
  end

  resource "html5lib" do
    url "https://files.pythonhosted.org/packages/ac/b6/b55c3f49042f1df3dcd422b7f224f939892ee94f22abcf503a9b7339eaf2/html5lib-1.1.tar.gz"
    sha256 "b2e5b40261e20f354d198eae92afc10d750afb487ed5e50f9c4eaf07c184146f"

    # Apply Fedora's upstreamed patch to support Python 3.14+
    # Ref: https://src.fedoraproject.org/rpms/python-html5lib/blob/rawhide/f/583.patch
    patch do
      url "https://github.com/html5lib/html5lib-python/commit/379f9476c2a5ee370cd7ec856ee9092cace88499.patch?full_index=1"
      sha256 "97ae2474704eedf72dc5d5c46ad86e2144c10022ea950cb1c42a9ad894705014"
      type :unofficial
      resolves "https://github.com/html5lib/html5lib-python/pull/583"
    end

    # Python 3.14 with setuptools 81+ compatibility (`pkg_resources` removal)
    patch do
      url "https://github.com/html5lib/html5lib-python/commit/1dbc19cd6db72cb919885827bc4883423e0cb647.patch?full_index=1"
      sha256 "5951b823f353dd70806ad6e163ab8f46899496c1e8bb53970c99abe8d1df1a78"
      type :unofficial
      resolves "https://github.com/html5lib/html5lib-python/pull/592"
    end
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  resource "webencodings" do
    url "https://files.pythonhosted.org/packages/d5/a0/8fd707bcb776a7be556bad06a2ea5fb9bd519df78ef8e26f70ccf0f38bff/webencodings-0.6.1.tar.gz"
    sha256 "565f9ad031c702dae404e27a099e3e09186a3ab1b9520f06d215502b651fd910"
  end

  # Workaround to build with ICU 79+ until QtWebEngine updates V8
  # https://github.com/v8/v8/commit/f607706154eabc4a949628a88b38dbe95cd2274c
  patch do
    file "Patches/node/icu4c-79.patch"
    directory "src/3rdparty/chromium/v8"
    type :unofficial # cherry-picked from V8 but not in Qt yet
  end

  deny_network_access!

  def install
    venv = virtualenv_create(buildpath/"venv", python3)
    venv.pip_install resources, build_isolation: false
    ENV.prepend_path "PYTHONPATH", venv.site_packages

    # Allow -march options to be passed through as Chromium builds runtime
    # detected code and arm64 compilation will fail if shim removes -march
    ENV.runtime_cpu_detection

    # Work around GN requiring clang in clangBasePath/bin
    inreplace "src/3rdparty/chromium/build/toolchain/apple/toolchain.gni",
              'rebase_path("$clang_base_path/bin/", root_build_dir)', '""'

    # FEATURE_qtwebengine_build=ON prevents silently building only Qt PDF
    args = %W[
      -DCMAKE_STAGING_PREFIX=#{prefix}
      -DFEATURE_qtwebengine_build=ON
      -DFEATURE_webengine_proprietary_codecs=ON
      -DFEATURE_webengine_kerberos=ON
      -DNinja_EXECUTABLE=#{which("ninja")}
    ]

    # Chromium always uses bundled libraries on macOS
    args += if OS.mac?
      # Cannot deploy to version later than 14, due to functions obsoleted in macOS 15.0
      # https://issues.chromium.org/issues/327458809
      deploy = [MacOS.version, MacOSVersion.from_symbol(:sonoma)].min

      %W[
        -DCMAKE_OSX_DEPLOYMENT_TARGET=#{deploy}.0
        -DFEATURE_webengine_native_spellchecker=ON
        -DQT_NO_APPLE_SDK_AND_XCODE_CHECK=ON
      ]
    else
      # The vendored copy of `libvpx` is required for VA-API hardware acceleration,
      # see https://codereview.qt-project.org/c/qt/qtwebengine/+/454908
      #
      # The vendored copy of `re2` is used to avoid rebuilds with `re2` version
      # bumps and due to frequent API incompatibilities in Qt's copy of Chromium.
      #
      # The vendored copy of `ffmpeg` is used due to Chromium's usage of private API
      # Issue ref: https://issues.chromium.org/issues/40218408
      %w[
        -DFEATURE_webengine_ozone_x11=ON
        -DFEATURE_webengine_system_alsa=ON
        -DFEATURE_webengine_system_freetype=ON
        -DFEATURE_webengine_system_gbm=ON
        -DFEATURE_webengine_system_harfbuzz=ON
        -DFEATURE_webengine_system_icu=ON
        -DFEATURE_webengine_system_lcms2=ON
        -DFEATURE_webengine_system_libevent=ON
        -DFEATURE_webengine_system_libjpeg=ON
        -DFEATURE_webengine_system_libpng=ON
        -DFEATURE_webengine_system_libxml=ON
        -DFEATURE_webengine_system_libwebp=ON
        -DFEATURE_webengine_system_minizip=ON
        -DFEATURE_webengine_system_opus=ON
        -DFEATURE_webengine_system_pulseaudio=ON
        -DFEATURE_webengine_system_snappy=ON
        -DFEATURE_webengine_system_zlib=ON
        -DFEATURE_webengine_vaapi=ON
      ]
    end

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX, find_framework: "FIRST")
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Some config scripts will only find Qt in a "Frameworks" folder
    frameworks.install_symlink lib.glob("*.framework") if OS.mac?
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      project(test VERSION 1.0.0 LANGUAGES CXX)
      find_package(Qt6 REQUIRED COMPONENTS WebEngineWidgets)
      add_executable(test main.cpp)
      target_link_libraries(test PRIVATE Qt6::WebEngineWidgets)
    CMAKE

    (testpath/"test.pro").write <<~QMAKE
      QT      += webenginewidgets
      TARGET   = test
      CONFIG  += console
      CONFIG  -= app_bundle
      TEMPLATE = app
      SOURCES += main.cpp
    QMAKE

    (testpath/"main.cpp").write <<~CPP
      #include <QApplication>
      #include <QTimer>
      #include <QWebEngineView>

      int main(int argc, char *argv[]) {
        QApplication app(argc, argv);
        QWebEngineView view;
        view.setUrl(QUrl(QStringLiteral("https://brew.sh/")));
        view.show();
        QTimer::singleShot(2000, &app, SLOT(quit()));
        return app.exec();
      }
    CPP

    ENV["LC_ALL"] = "en_US.UTF-8"
    ENV["QT_QPA_PLATFORM"] = "minimal"
    ENV.delete "CPATH" if OS.mac?

    system "cmake", "-S", ".", "-B", "cmake"
    system "cmake", "--build", "cmake"
    system "./cmake/test"

    mkdir "qmake" do
      system formula_opt_bin("qtbase")/"qmake", testpath/"test.pro"
      system "make"
      system "./test"
    end

    flags = shell_output("pkgconf --cflags --libs Qt6WebEngineWidgets").chomp.split
    system ENV.cxx, "-std=c++17", "main.cpp", "-o", "test", *flags
    system "./test"
  end
end
