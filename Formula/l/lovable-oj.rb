class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.20.tar.gz"
  sha256 "0c0645d742d4369af7440ca266968d9e5cef356f19a738fca250ecfb4a23a422"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "c161add98613022619036605db4a853de16240cdde0f70090ce273bdd22509ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2b007c435482d70714ea055d5878355ec3e4d572a7352abfb44cab95825909e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2419da267fa90a63e523ab01fb06b0ef1e5d8fc03994af030fc90c3f2dd813f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a15fa71f6ce1130bb394b393d4590edae819f4ae90aef8e4180563fd815be40"
    sha256 cellar: :any,                 arm64_linux:       "a4957fc45f48e7a1f8b78d43cb1f8b76810069441f9e10aa096e3ef465f9a35b"
    sha256 cellar: :any,                 x86_64_linux:      "6f13a7d791b306c2b2a3925f2da521065fb1383f87d6e7d950884b8ada9e52aa"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `v8` crate downloads binaries at build-time
  allow_network_access! :build

  def install
    # Work around SIGKILL on arm64 linux runner from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if github_arm64_linux
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm") if OS.linux?

    system "cargo", "install", *std_cargo_args(path: "crates/oj")
  end

  test do
    (testpath/"index.html").write <<~HTML
      <!doctype html>
      <div id="app"></div>
      <script type="module" src="/src/main.js"></script>
    HTML
    (testpath/"src/main.js").write <<~JS
      document.getElementById("app").textContent = "hello " + "oj";
    JS

    assert_match version.to_s, shell_output("#{bin}/oj --version")
    system bin/"oj", "build"
    assert_match "hello oj", (testpath/"dist/assets").glob("*.js").map(&:read).join
  end
end
