class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "1526c7cb17346a6f937116037901cc20a1dda4d64582066a7e84dc1671fe323e"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "12dc54853b1d5ab6c5222e9f3631265cb08e30bdb61538458b05294bef5dfe26"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "463f42dae21562d84f16faee3e8063d241a26e33c20675a38795b64435d29ec5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9981eb21adad5e8aa27f2eeb20f200767a68f2314a66738bbfa6035869a2e270"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8eefe322564fdf41b849bfd0bda79063e79b854a2ab5a076ec6c52740a7a424a"
    sha256 cellar: :any,                 arm64_linux:       "a08037c97f12208d625044e7e457066ee7e54661e30a565a394fef4f3273be2f"
    sha256 cellar: :any,                 x86_64_linux:      "562a3efb7e8a8273ea85917264be9afed66c552bc234c5d2287fe393362e194e"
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
