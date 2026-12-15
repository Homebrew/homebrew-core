class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.15.tar.gz"
  sha256 "d80660916d26f62a4854b65808397180cdee572f7506dd570bf949c57b74ca65"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "f8d32254c814de7484cd921ac84648c598683b4943fa3415623c9f0e891ec105"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b8979a89c4e694a60cf5cba3663abf7a924c7af8a27555121a688f1cc0f214a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "647f85b74d22277d1a592be0d2c21c09a2fc4dc9f165d3f4f1fc083e24938a17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee636f5c197cfd83e8a52d929945c36eec3df55aafe1e4b54c683b79c21caab8"
    sha256 cellar: :any,                 arm64_linux:       "c2a7e16b9ced4c5acbbdcbef817cad1ee069b4f7db0b9b2a451a941a4ca18043"
    sha256 cellar: :any,                 x86_64_linux:      "623eb6448256ecfafbb68fbf0ecdc568886f06a086eadbc07829d053cf91c72f"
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
