class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.17.tar.gz"
  sha256 "1181a8f296fc70b38a3be4d94f273d56b16bb694be5efebf28ab59cbcdc028b4"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "24a52ffb24a0824958913307bd0d3b2fecc6913e2089db980433fb1d486e6434"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c0628c9759eeac39767b7c409e26a37b825cd9b90f7e9c8c9538f183b6ae322b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54d0a1c195d4b92a12f43e2fe075d7b28035a1c22fe2eb68033fd6f2fd7a2fe8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f765519c400286b4821e9953bdc1e7939f384fb791aaa713a59042c16ffaf414"
    sha256 cellar: :any,                 arm64_linux:       "9d6be5f50a9101e5425f06757111847f42643f947784dc26c0e469e8007e2066"
    sha256 cellar: :any,                 x86_64_linux:      "c9654589547592ffa70924c7afd2dec782f7d8298cfbac5d4791f3afa18de655"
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
