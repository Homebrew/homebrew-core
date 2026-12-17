class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.18.tar.gz"
  sha256 "683db36817d70723e34e6ce7895f5de47015d555f4c15194165b78c652232cd1"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "a057411907745ee1f44b88fb564b23c3f31e6faee57257b95d127851e171a9af"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e8ded02cefd94d464ad6298d27a8b05bb11e0bc4e7ffb2e4e78c1fdfba88f0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be370d7a825558953859adc7af23b2980b3dc37b5ff4eb160d0ea1cdd4c6494c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb063182b809d2549047ca1f8f870fac62b833ebfbcd8d4fb7f57b6f3a4a2db4"
    sha256 cellar: :any,                 arm64_linux:       "6c942d019d114873c4ad279033bd70c987bf6c0b82f0af206d2791dcc333fdef"
    sha256 cellar: :any,                 x86_64_linux:      "10a86a367347cf933513f429b60d724854432b2c614172248c32d1719323d18a"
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
