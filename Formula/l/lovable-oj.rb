class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.10.tar.gz"
  sha256 "667b32e2bdd4484eacc1066c68dfc97528f404ac4e045962d2e6a8ef14afc8c6"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "f8f7e061def09f3aeae4b94a5f8069525391e6133ea8e6fb06d3bafb5dd2270d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9aac8fc946f8597274432300d265b27230d3b9a3f9c2d4ed57d257ad9a49909c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a07f422f073f539ca0af5ec9d0ea61123bea7e1d6b5cca808b298a76f6708dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8371cab508bd3d8a0ecc8e97626d2dcb53d3c7aae6fc1511d308fe9a6b5b1fc"
    sha256 cellar: :any,                 arm64_linux:       "5310bd66ff6e19843f5899ed9d4ecfba250f18777495849cedb497fcdfaa4156"
    sha256 cellar: :any,                 x86_64_linux:      "b552264aa9541f84ec5d6ffd4b969bbca527af7a846dea5e96dab20dc6c2d329"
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
