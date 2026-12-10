class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.11.tar.gz"
  sha256 "214fcc6eaf28fcf06c368e7af6398736e5282d100ede39f3fb6fbf6e220c7a81"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "13c26333c30d5be56f7d59e791068c12cc8e05bf53a6927ffcc9a656fe91c894"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec7f619b3c15bf1cac364117f5645fbb07eb5b50c3877643065e76e4ac4d818a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21cb0f2d06a059562bcb5383402226e04ca9665937bdcc12f20b481226129763"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a8042e260ab7a8570ffc232bcc4c3cca0a6e61a79cca1780a26ad717c4e0b078"
    sha256 cellar: :any,                 arm64_linux:       "3c3eeefdcaf15311fb2c0ab7188b179f7c219cfa721c130c117b28ae9fed3109"
    sha256 cellar: :any,                 x86_64_linux:      "5dc72b6f7047dceaae0c6024da9d58a5755e3f5b6864e1ae9f268a9373ea5b7d"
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
