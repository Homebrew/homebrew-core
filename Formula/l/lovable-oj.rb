class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.13.tar.gz"
  sha256 "58cc92e825889115c5d00ca3d3b94c2f9c3d2dda0092561485448d9aebab913b"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "6b2e52fcd713e73bea94d584e48128548dff9d8431eb5f22e23e6d7b81ee139f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e49cd348b7c1b2cbfd6a883abb6f0b01f30e7fb71809282afc373811eeeccb00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a322cd3c2e87f94c0e6755f2d048660ed0dbe8d2b88b675485ab2fa8a1b109df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2bff8c589da019323ca8ee92674d3e3165670cfad3fcf396d801ddabfd310b26"
    sha256 cellar: :any,                 arm64_linux:       "c964fd620563baa1f73858cf667a5fc649ffdf49a4bdcba8adb9375d692aaf2f"
    sha256 cellar: :any,                 x86_64_linux:      "3f24cd80b75ff124ad4646b43a8457a446ab1909865c7387d3d2f56a385613ee"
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
