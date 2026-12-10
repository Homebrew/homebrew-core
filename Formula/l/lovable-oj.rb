class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.10.tar.gz"
  sha256 "667b32e2bdd4484eacc1066c68dfc97528f404ac4e045962d2e6a8ef14afc8c6"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "379acf70456607782c66b1679858c886f1ee3631461c68a834f63922fdf8612d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92267bf7d9e59b96ef3bb7793214965a9de8b3dcc99592a10f7a29c995a5c74d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21797bf2f415364309a7899bee499c87f066aa78fde8e6f2bb935211d343d13e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b9557060231d7ee4cc52c80310d0e96ce9a190ed75d13e1eeb79e3bad2b25066"
    sha256 cellar: :any,                 arm64_linux:       "a2a0ad8f71573bb7f06e20808b7790f9e4726fcae96e60f39ef4e05279eb1184"
    sha256 cellar: :any,                 x86_64_linux:      "e0e754987dca0ba4785d1ff3fadd7a009d733bef2b2059eec81adb8daa01aa4b"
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
