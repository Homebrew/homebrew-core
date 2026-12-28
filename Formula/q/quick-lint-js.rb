class QuickLintJs < Formula
  desc "Find bugs in your JavaScript code"
  homepage "https://quick-lint-js.com/"
  url "https://c.quick-lint-js.com/releases/3.2.0/source/quick-lint-js-3.2.0.tar.gz"
  sha256 "f17b39726622637946136076c406e89d3a98ae363d5e3c2a93ab1139bf0e828d"
  license "GPL-3.0-or-later"
  revision 17
  head "https://github.com/quick-lint/quick-lint-js.git", branch: "master"

  bottle do
    manifest_sha256 "e6cc2d925e3dae2bfc3b55e36031a70270466913a26604b41acac3043f802675"
    sha256 cellar: :any, arm64_golden_gate: "23f697e6bd79074957c8f3348b5561218a7441d8747c106bb79d132ee1e58f2a"
    sha256 cellar: :any, arm64_tahoe:       "c9a8a77efbe6dd95f1556d137d2142106604f4de1935c1cb80fa3ce81b9034f5"
    sha256 cellar: :any, arm64_sequoia:     "20ca0b3d6e4fcb841512be1c2494e1eb2a0edb533ee6484c566dbde44ffaf9ac"
    sha256 cellar: :any, arm64_linux:       "e4d6e4b46f7ed3b8e70126f8dedb2e12b5bd6544c7e4f5dc64a681fb792d51a6"
    sha256 cellar: :any, x86_64_linux:      "5159690dd5f1361ffbb5a15e4942cceb8916093af0dbf862aeb45cabc7ac79d0"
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
