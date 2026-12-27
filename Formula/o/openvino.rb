class Openvino < Formula
  include Language::Python::Virtualenv

  desc "Open Visual Inference And Optimization toolkit for AI inference"
  homepage "https://docs.openvino.ai"
  url "https://github.com/openvinotoolkit/openvino/archive/refs/tags/2026.5.1.tar.gz"
  sha256 "0321ace1d8a8e91b1e018cdf8df99ba142cca33ec1d36cddeb7236c081c50878"
  license "Apache-2.0"
  revision 2
  compatibility_version 10
  head "https://github.com/openvinotoolkit/openvino.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5aa5ec7e44192d238c368fbe9f23892a4205155620edcfa69a0b7af2b7c0d848"
    sha256 cellar: :any, arm64_golden_gate: "8d4728523837652d0aac80b1c05039d4358bace2fbdc71d05eee9018248d0d78"
    sha256 cellar: :any, arm64_tahoe:       "88158f934a3113f0624c4f82ba055100e985407b647d3edaf66f422b1618c1c3"
    sha256 cellar: :any, arm64_sequoia:     "a7c7598a2e5973210eb1dd8549f113f9ee4680a765c01660de64c8b17851d130"
    sha256               arm64_linux:       "2cd0d12c4a112e3365f574386060f8dc4cc184f80d001a064441dd0e3dbcac47"
    sha256               x86_64_linux:      "1bdd36c084ae6127f00139419184e926ce9ad680350fce133b9f66f79c76b5b8"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "flatbuffers" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "pybind11" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "abseil"
  depends_on "nlohmann-json"
  depends_on "numpy"
  depends_on "onnx"
  depends_on "protobuf"
  depends_on "pugixml"
  depends_on "snappy"
  depends_on "tbb"

  on_linux do
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "opencl-clhpp-headers" => :build
    depends_on "opencl-headers" => :build
    depends_on "patchelf" => :build
    depends_on "rapidjson" => :build
    depends_on "opencl-icd-loader"

    resource "onednn_gpu" do
      url "https://github.com/uxlfoundation/oneDNN/archive/ea401d0eac9f4b7abb2fc52a38eb59bc17fe6067.tar.gz"
      version "ea401d0eac9f4b7abb2fc52a38eb59bc17fe6067"
      sha256 "d9526e3a127c12ad7b1419234125ea445dc62241f335a8ff21789e28802a9837"

      livecheck do
        url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_gpu/thirdparty/onednn_gpu?ref=#{LATEST_VERSION}"
        strategy :json do |json|
          json["sha"]
        end
      end
    end

    resource "ternocl" do
      url "https://github.com/libxsmm/TernOCL/archive/43ce83e1cdec77ecf83bf5680b1d4393d1b1e7e6.tar.gz"
      version "43ce83e1cdec77ecf83bf5680b1d4393d1b1e7e6"
      sha256 "3788438366201dfa83e9b5a3c574fcb2f19a4f7b7fc46930a522a402f1d560b8"

      livecheck do
        url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_gpu/thirdparty/TernOCL?ref=#{LATEST_VERSION}"
        strategy :json do |json|
          json["sha"]
        end
      end
    end
  end

  on_arm do
    depends_on "scons" => :build

    resource "arm_compute" do
      url "https://github.com/ARM-software/ComputeLibrary/archive/ff4646a9683aa80f74527e8d7ee3b42061040505.tar.gz"
      version "ff4646a9683aa80f74527e8d7ee3b42061040505"
      sha256 "926a1c606049da583f4d8bd1d6762c55b731822330bad257b3b6345c90229845"

      livecheck do
        url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_cpu/thirdparty/ComputeLibrary?ref=#{LATEST_VERSION}"
        strategy :json do |json|
          json["sha"]
        end
      end
    end
    resource "arm_kleidiai" do
      url "https://github.com/ARM-software/kleidiai/archive/dc50c2e68d2eb28efe17c835c754f1d6421f30e8.tar.gz"
      version "dc50c2e68d2eb28efe17c835c754f1d6421f30e8"
      sha256 "e2032ce93f2cdd2cd7f698ba2a5f216a446a12a8c918d79e7e398476dba80c8b"

      livecheck do
        url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_cpu/thirdparty/kleidiai?ref=#{LATEST_VERSION}"
        strategy :json do |json|
          json["sha"]
        end
      end
    end
  end

  # Header only library, keep in sync with corresponded submodule version on release tag, i.e.
  # https://github.com/openvinotoolkit/openvino/tree/2026.5.0/thirdparty
  # currently there is no possibility to use latest xbyak from homebrew
  resource "xbyak" do
    on_intel do
      url "https://github.com/herumi/xbyak/archive/refs/tags/v7.37.tar.gz"
      sha256 "eb66c5d23d3983dd855cb230e0dcb02fa24307bdfa826844ec94491a344aacaf"

      livecheck do
        url "https://api.github.com/repos/openvinotoolkit/openvino/contents/thirdparty/xbyak?ref=#{LATEST_VERSION}"
        regex(/project\(xbyak\s+.*?VERSION\s+(\d+(?:\.\d+)+)/i)
        strategy :json do |json, regex|
          revision = json["sha"]
          next if revision.blank?

          cmake = Homebrew::Livecheck::Strategy.page_content(
            "https://raw.githubusercontent.com/herumi/xbyak/#{revision}/CMakeLists.txt",
          )
          cmake[:content]&.scan(regex)&.map { |match| match[0] }
        end
      end
    end
  end

  resource "mlas" do
    url "https://github.com/openvinotoolkit/mlas/archive/d1bc25ec4660cddd87804fcf03b2411b5dfb2e94.tar.gz"
    version "d1bc25ec4660cddd87804fcf03b2411b5dfb2e94"
    sha256 "0a44fbfd4b13e8609d66ddac4b11a27c90c1074cde5244c91ad197901666004c"

    livecheck do
      url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_cpu/thirdparty/mlas?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  resource "onednn_cpu" do
    url "https://github.com/openvinotoolkit/oneDNN/archive/12bc410b707814ea1e9082094cb2e930c9e6c319.tar.gz"
    version "12bc410b707814ea1e9082094cb2e930c9e6c319"
    sha256 "461bd8b66e4f2bc1e9863a602607825a6b73828acfbfb167906650f805e914ab"

    livecheck do
      url "https://api.github.com/repos/openvinotoolkit/openvino/contents/src/plugins/intel_cpu/thirdparty/onednn?ref=#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  resource "openvino-telemetry" do
    url "https://files.pythonhosted.org/packages/a2/bf/76920d5b652e4a7274f4d63e1e12daf2c8265ead36bba02be81563513c0a/openvino_telemetry-2026.5.1.tar.gz"
    sha256 "52524b9c3b483c2fa78c9d542f4a181f26edeef6a07a21d0690a91e4eb7da1aa"

    livecheck do
      url :url
    end
  end

  deny_network_access!

  def install
    # Homebrew Protobuf uses the release number as its major version.
    inreplace "thirdparty/dependencies.cmake", "Protobuf_VERSION_MINOR", "Protobuf_VERSION_MAJOR"

    enable_gpu = OS.linux? && Hardware::CPU.intel?

    # Remove bundled dependencies so the formula dependencies are used.
    dependencies = %w[thirdparty/ocl
                      thirdparty/xbyak thirdparty/gflags
                      thirdparty/ittapi thirdparty/snappy
                      thirdparty/pugixml thirdparty/protobuf
                      thirdparty/onnx/onnx thirdparty/flatbuffers
                      src/plugins/intel_cpu/thirdparty/mlas
                      src/plugins/intel_cpu/thirdparty/onednn
                      src/plugins/intel_gpu/thirdparty/rapidjson
                      src/plugins/intel_gpu/thirdparty/onednn_gpu
                      src/plugins/intel_cpu/thirdparty/ComputeLibrary]
    dependencies.each { |d| rm_r(buildpath/d) }

    resource("mlas").stage buildpath/"src/plugins/intel_cpu/thirdparty/mlas"
    resource("onednn_cpu").stage buildpath/"src/plugins/intel_cpu/thirdparty/onednn"
    if enable_gpu
      resource("onednn_gpu").stage buildpath/"src/plugins/intel_gpu/thirdparty/onednn_gpu"
      resource("ternocl").stage buildpath/"src/plugins/intel_gpu/thirdparty/TernOCL"
    end

    if Hardware::CPU.arm?
      resource("arm_compute").stage buildpath/"src/plugins/intel_cpu/thirdparty/ComputeLibrary"
      resource("arm_kleidiai").stage buildpath/"src/plugins/intel_cpu/thirdparty/kleidiai"
    else
      resource("xbyak").stage buildpath/"thirdparty/xbyak"
    end

    cmake_args = %w[
      -DENABLE_TESTS=OFF
      -DENABLE_CLANG_FORMAT=OFF
      -DENABLE_NCC_STYLE=OFF
      -DENABLE_OV_JAX_FRONTEND=OFF
      -DENABLE_OV_GGUF_FRONTEND=ON
      -DENABLE_PROFILING_ITT=OFF
      -DENABLE_JS=OFF
      -DENABLE_TEMPLATE=OFF
      -DENABLE_INTEL_NPU=OFF
      -DENABLE_PYTHON=OFF
      -DENABLE_SAMPLES=OFF
      -DCPACK_GENERATOR=BREW
      -DENABLE_SYSTEM_PUGIXML=ON
      -DENABLE_SYSTEM_TBB=ON
      -DENABLE_SYSTEM_PROTOBUF=ON
      -DENABLE_SYSTEM_FLATBUFFERS=ON
      -DENABLE_SYSTEM_SNAPPY=ON
      -DProtobuf_USE_STATIC_LIBS=OFF
      -DOV_FORCE_ADHOC_SIGN=ON
    ]
    cmake_args << "-DPython3_EXECUTABLE=#{python3}"
    cmake_args << (enable_gpu ? "-DENABLE_INTEL_GPU=ON" : "-DENABLE_INTEL_GPU=OFF")
    cmake_args += %w[-DENABLE_SYSTEM_OPENCL=ON -DGPU_RT_TYPE=OCL] if enable_gpu

    if OS.mac?
      cmake_args << "-DCMAKE_OSX_DEPLOYMENT_TARGET=#{MacOS.version}.0"
      ENV["MACOSX_DEPLOYMENT_TARGET"] = "#{MacOS.version}.0"
    end
    if OS.linux? && Hardware::CPU.arm?
      # Issue 1: Fix linking failure of certain binaries as Scons disables superenv

      # Issue 2:
      # On Linux ARM64, OpenVINO's shared frontends can acquire direct NEEDED entries
      # for Abseil libraries through Homebrew's shared Protobuf/ONNX CMake targets
      # (e.g. protobuf::libprotobuf-lite -> absl::hash). OpenVINO's BREW packaging
      # RPATH only points at its own libdir, so add Homebrew's libdir explicitly to
      # let the dynamic loader resolve libabsl_*.so at runtime.
      rpaths = [
        lib,
        HOMEBREW_PREFIX/"lib",
        formula_opt_lib("abseil"),
        formula_opt_lib("protobuf"),
        formula_opt_lib("onnx"),
      ].uniq.join(";")

      inreplace "cmake/developer_package/packaging/common-libraries.cmake",
                'set(CMAKE_INSTALL_RPATH "${CMAKE_INSTALL_PREFIX}/${OV_CPACK_LIBRARYDIR}")',
                "set(CMAKE_INSTALL_RPATH \"#{rpaths}\")"

      cmake_args << "-DCMAKE_BUILD_RPATH=#{rpaths}"
    end

    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # build & install python bindings
    ENV["OPENVINO_BINARY_DIR"] = buildpath/"build"
    ENV["PY_PACKAGES_DIR"] = site_packages = Language::Python.site_packages(python3)
    ENV["WHEEL_VERSION"] = version
    ENV["SKIP_RPATH"] = "1"
    ENV["PYTHON_EXTENSIONS_ONLY"] = "1"
    ENV["CPACK_GENERATOR"] = "BREW"
    module_rpath = rpath(source: libexec/site_packages/"openvino")
    ENV.append "LDFLAGS", "-Wl,-rpath,#{module_rpath}"
    onnx_rpath = rpath(source: libexec/site_packages/"openvino/frontend/onnx")
    ENV.append "LDFLAGS", "-Wl,-rpath,#{onnx_rpath}"

    inreplace "pyproject.toml" do |s|
      # Allow our newer `numpy`
      s.gsub! "numpy>=1.16.6,<2.6.0", "numpy>=1.16.6"
      # use our `cmake` instead of the PyPI cmake wheel
      s.gsub!(/^\s*"cmake[^"\n]*",?\s*\n/, "")
    end

    python_resources = resources.select { |r| r.url.start_with?("https://files.pythonhosted.org/") }
    venv = virtualenv_create(libexec, python3)
    venv.pip_install python_resources, build_isolation: false
    venv.pip_install_and_link ".", build_isolation: false
    (prefix/Language::Python.site_packages(python3)/"homebrew-openvino.pth").write venv.site_packages
  end

  test do
    pkg_config_flags = shell_output("pkgconf --cflags --libs openvino tbb pugixml").chomp.split

    (testpath/"openvino_available_devices.c").write <<~C
      #include <openvino/c/openvino.h>
      #include <stdio.h>

      #define OV_CALL(statement) do {                                       \
          int _ov_status = (statement);                                     \
          if (_ov_status != 0) {                                            \
              fprintf(stderr, "OV_CALL failed: %s at %s:%d (status=%d)\\n", \
                      #statement, __FILE__, __LINE__, _ov_status);          \
              return 1;                                                     \
          }                                                                 \
      } while (0)

      int main() {
          ov_core_t* core = NULL;
          char* ret = NULL;
          OV_CALL(ov_core_create(&core));
          OV_CALL(ov_core_get_property(core, "CPU", "AVAILABLE_DEVICES", &ret));
      #if !defined(__APPLE__) && !defined(__aarch64__)
          // FIXME: checking `GPU` fails on aarch64 Linux.
          OV_CALL(ov_core_get_property(core, "GPU", "AVAILABLE_DEVICES", &ret));
      #endif
          OV_CALL(ov_core_get_property(core, "AUTO", "SUPPORTED_PROPERTIES", &ret));
          OV_CALL(ov_core_get_property(core, "MULTI", "SUPPORTED_PROPERTIES", &ret));
          OV_CALL(ov_core_get_property(core, "HETERO", "SUPPORTED_PROPERTIES", &ret));
          OV_CALL(ov_core_get_property(core, "BATCH", "SUPPORTED_PROPERTIES", &ret));
          ov_core_free(core);
          return 0;
      }
    C
    system ENV.cc, testpath/"openvino_available_devices.c", *pkg_config_flags,
                   "-o", testpath/"openvino_devices_test"
    system testpath/"openvino_devices_test"

    (testpath/"openvino_available_frontends.cpp").write <<~CPP
      #include <openvino/frontend/manager.hpp>
      #include <iostream>

      int main() {
        ov::frontend::FrontEndManager manager;
        // GGUF is intentionally hidden from get_available_front_ends() in 2026.5.
        if (!manager.load_by_framework("gguf")) {
          std::cerr << "Failed to load the GGUF frontend";
          return 1;
        }
        std::cout << manager.get_available_front_ends().size();
        return 0;
      }
    CPP
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.13)
      project(openvino_frontends_test)
      set(CMAKE_CXX_STANDARD 17)
      add_executable(${PROJECT_NAME} openvino_available_frontends.cpp)
      find_package(OpenVINO REQUIRED COMPONENTS Runtime IR ONNX TensorFlow TensorFlowLite Paddle PyTorch)
      target_link_libraries(${PROJECT_NAME} PRIVATE openvino::runtime)
    CMAKE

    system "cmake", testpath.to_s
    system "cmake", "--build", testpath.to_s
    assert_equal "6", shell_output(testpath/"openvino_frontends_test").strip

    system python3, "-c", <<~PYTHON
      import openvino as ov
      assert '#{version}' in ov.__version__
      ov.Core()
    PYTHON
  end
end
