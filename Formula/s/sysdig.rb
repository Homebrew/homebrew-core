class Sysdig < Formula
  desc "System-level exploration and troubleshooting tool"
  homepage "https://sysdig.com/"
  url "https://github.com/draios/sysdig/archive/refs/tags/0.41.4.tar.gz"
  sha256 "36daa6a06705569fcc9b0579992e2457494003aea0065eabf54b3e16d67511f7"
  license all_of: [
    "Apache-2.0",
    { any_of: ["GPL-2.0-only", "MIT"] },                  # `falcosecurity-libs`, driver/
    { "GPL-2.0-only" => { with: "Linux-syscall-note" } }, # `falcosecurity-libs`, userspace/libscap/compat/
  ]
  revision 4
  head "https://github.com/draios/sysdig.git", branch: "dev"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7db211c65bda4e852cb6cf6e3e6b198ea96d90cb55506c2ab7bc9455f321b2b0"
    sha256                               arm64_golden_gate: "ddbfe97c5c68df66663541fac03c0b62519951b1643cfb366c5c34de189df0bb"
    sha256                               arm64_tahoe:       "c1eafef500b305c7d4a754f6edf6894336ec38ba168fb4a2d1feded291bb1e4d"
    sha256                               arm64_sequoia:     "44b1343fca5533f7cb2b3e790c7d5f19482d10639e5bad9d939620722a85a437"
    sha256                               arm64_sonoma:      "b409e1941b49c9f58c06e01562646d600902e7f3ec9a0e534ea6a763a3c5125a"
    sha256                               sonoma:            "0b1d1289931d1428eb36e3cbe85051e944eafd2c731648b03b5181a749f0acab"
    sha256                               arm64_linux:       "82711f9f2836f79924436860cba749cc2819f14ae2f71cedf8e72c75e1a8c9b4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3d25a86f4a35852a81c81d1dae2b4b328700ccb61e1fe5048ca7f0cf24a8485f"
  end

  # FIXME: switch to brewed `falcosecurity-libs`
  # once sysdig supports the most recent version
  depends_on "cmake" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "valijson" => :build
  depends_on "jsoncpp"
  depends_on "luajit"
  depends_on "ncurses" # for `newterm` function
  depends_on "re2" # Move to `on_macos` block once it depends on `falcosecurity-libs`
  depends_on "tbb" # Move to `on_macos` block once it depends on `falcosecurity-libs`
  depends_on "uthash" # for `falcosecurity-libs`
  depends_on "yaml-cpp"

  on_linux do
    depends_on "elfutils" # for `falcosecurity-libs`
    depends_on "zlib-ng-compat" # for `falcosecurity-libs`
  end

  link_overwrite "etc/bash_completion.d/sysdig"

  resource "falcosecurity-libs" do
    url "https://github.com/falcosecurity/libs/archive/refs/tags/0.21.0.tar.gz"
    sha256 "9e977001dd42586df42a5dc7e7a948c297124865a233402e44bdec68839d322a"

    livecheck do
      url "https://raw.githubusercontent.com/draios/sysdig/refs/tags/#{LATEST_VERSION}/cmake/modules/falcosecurity-libs.cmake"
      regex(/set\(FALCOSECURITY_LIBS_VERSION\s+"v?(\d+(?:\.\d+)+)"\)/i)
    end
  end

  # More info on https://gist.github.com/juniorz/9986999
  resource "homebrew-sample_file", :test do
    url "https://gist.githubusercontent.com/juniorz/9986999/raw/a3556d7e93fa890a157a33f4233efaf8f5e01a6f/sample.scap"
    sha256 "efe287e651a3deea5e87418d39e0fe1e9dc55c6886af4e952468cd64182ee7ef"
  end

  # Fix inclusion of removed `zlib.cmake` module
  patch do
    url "https://github.com/draios/sysdig/commit/1f4565219b74c8b8ff9084425e24c50b43ec3d7b.patch?full_index=1"
    sha256 "6002ab9759c08e79d6382b48e43f47e70cf07141981be5a1717bdc4ad503402a"
    type :unofficial
    resolves "https://github.com/draios/sysdig/pull/2176"
  end

  deny_network_access!

  def install
    # Disable container plugin which downloads prebuilt on Linux.
    # Can use CMake option if https://github.com/draios/sysdig/pull/2191 is merged
    inreplace "CMakeLists.txt", /^include\(container_plugin\)/, "# \\0"

    falco_prefix = libexec/"falcosecurity-libs"

    # Copied installation options from `falcosecurity-libs` formula
    resource("falcosecurity-libs").stage do
      falcosecurity_libs_version = resource("falcosecurity-libs").version
      args = %W[
        -DBUILD_DRIVER=OFF
        -DBUILD_LIBSCAP_GVISOR=OFF
        -DBUILD_LIBSCAP_EXAMPLES=OFF
        -DBUILD_LIBSINSP_EXAMPLES=OFF
        -DBUILD_SHARED_LIBS=ON
        -DCMAKE_INSTALL_RPATH=#{falco_prefix}/lib
        -DCREATE_TEST_TARGETS=OFF
        -DFALCOSECURITY_LIBS_VERSION=#{falcosecurity_libs_version}
        -DUSE_BUNDLED_DEPS=OFF
      ]
      system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: falco_prefix)
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    # Remove once brewed `falcosecurity-libs` is used
    ENV.prepend_path "PKG_CONFIG_PATH", falco_prefix/"lib/pkgconfig"

    # Workaround to find some headers
    # TODO: Fix upstream to use standard paths, e.g. sinsp.h -> libsinsp/sinsp.h
    ENV.append_to_cflags "-I#{falco_prefix}/include/falcosecurity/libsinsp"
    ENV.append_to_cflags "-I#{falco_prefix}/include/falcosecurity/driver" if OS.linux?

    # Keep C++ standard in sync with `abseil.rb`.
    args = %W[
      -DSYSDIG_VERSION=#{version}
      -DUSE_BUNDLED_DEPS=OFF
    ]

    # FIXME: remove after switching to brewed `falcosecurity-libs`
    args << "-DCMAKE_INSTALL_RPATH=#{falco_prefix}/lib"

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    testpath.install resource("homebrew-sample_file").files("sample.scap")
    output = shell_output("#{bin}/sysdig --read=#{testpath}/sample.scap")
    assert_match "/tmp/sysdig/sample", output
  end
end
