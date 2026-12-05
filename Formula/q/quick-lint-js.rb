class QuickLintJs < Formula
  desc "Find bugs in your JavaScript code"
  homepage "https://quick-lint-js.com/"
  url "https://c.quick-lint-js.com/releases/3.2.0/source/quick-lint-js-3.2.0.tar.gz"
  sha256 "f17b39726622637946136076c406e89d3a98ae363d5e3c2a93ab1139bf0e828d"
  license "GPL-3.0-or-later"
  revision 16
  head "https://github.com/quick-lint/quick-lint-js.git", branch: "master"

  bottle do
    manifest_sha256 "99e44e7f92f39fdc0cb449c8ca02a05451ba04a6150ccc2de46b875c4e856fab"
    sha256 cellar: :any, arm64_golden_gate: "97d6b64634177623f8506f79f4aa4c391ef100784113baa0da481f3dbfe0ade7"
    sha256 cellar: :any, arm64_tahoe:       "4681be601d9b3e5f517c245c892b5c60aca5def3ca324755949959cbcf2a2968"
    sha256 cellar: :any, arm64_sequoia:     "d763724a86b6315c6c64f0846b32d334ad1979eb242e5d70d41d89158a74cee6"
    sha256 cellar: :any, arm64_linux:       "583f1edca4a3532966e6d4de33c8c85cd1b12294a63e31e2862bf8bbbe9fd044"
    sha256 cellar: :any, x86_64_linux:      "7b5123d9c3ab2d823894fcde50639a2370bb5b9c4fd287ec6d315c20d2bbd450"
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
