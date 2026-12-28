class QuickLintJs < Formula
  desc "Find bugs in your JavaScript code"
  homepage "https://quick-lint-js.com/"
  url "https://c.quick-lint-js.com/releases/3.2.0/source/quick-lint-js-3.2.0.tar.gz"
  sha256 "f17b39726622637946136076c406e89d3a98ae363d5e3c2a93ab1139bf0e828d"
  license "GPL-3.0-or-later"
  revision 18
  head "https://github.com/quick-lint/quick-lint-js.git", branch: "master"

  bottle do
    manifest_sha256 "b2f1b26407e2021aa9685193dd40e536eed6d1315fcfb8a4895458a93821e7e4"
    sha256 cellar: :any, arm64_golden_gate: "593998968e4e5e26a85eb6266269f87579b15c653a662eab5b313dbb8d7afe62"
    sha256 cellar: :any, arm64_tahoe:       "147b6e7b84d97ef93f84982cabd63a72b9b1ace29dbb86ebbe1bdcfa9cc169f8"
    sha256 cellar: :any, arm64_sequoia:     "c8d1416e15599df1374656b8de77af79c4fbf6656513ed7578e22840e75abaed"
    sha256 cellar: :any, arm64_linux:       "ff5c59c92976a611e505bc73b3ed14ea6a8f5ed2a96ef9bc4c8543edc1c8c82e"
    sha256 cellar: :any, x86_64_linux:      "5310b84749f4af6d26c2c74d93562b8f8d9873761e5abf6cb5bafaf877046398"
  end

  deprecate! date: "2026-10-29", because: :repo_archived
  disable! date: "2027-10-29", because: :repo_archived

  depends_on "cmake" => :build
  depends_on "googletest" => :build
  depends_on "pkgconf" => :build
  depends_on "simdjson"

  fails_with :gcc do
    version "7"
    cause "requires C++17"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_TESTING=ON",
                    "-DQUICK_LINT_JS_ENABLE_BENCHMARKS=OFF",
                    "-DQUICK_LINT_JS_INSTALL_EMACS_DIR=#{elisp}",
                    "-DQUICK_LINT_JS_INSTALL_VIM_NEOVIM_TAGS=ON",
                    "-DQUICK_LINT_JS_USE_BUNDLED_GOOGLE_BENCHMARK=OFF",
                    "-DQUICK_LINT_JS_USE_BUNDLED_GOOGLE_TEST=OFF",
                    "-DQUICK_LINT_JS_USE_BUNDLED_SIMDJSON=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "ctest", "--verbose", "--parallel", ENV.make_jobs, "--test-dir", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"errors.js").write <<~EOF
      const x = 3;
      const x = 4;
    EOF
    assert_match "E0034", shell_output("#{bin}/quick-lint-js errors.js 2>&1", 1)

    (testpath/"no-errors.js").write 'console.log("hello, world!");'
    assert_empty shell_output("#{bin}/quick-lint-js no-errors.js")
  end
end
