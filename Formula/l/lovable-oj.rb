class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "ca275fcff32f66b519ae1f088d0afe926444a398ff8a4399906c664a057375cf"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "4107ec84a8d32d61b6ebd33184cfdf2d8a455712b192b23a0be8a26064965494"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34b790882652aa52dd1357320b44c285eebdb484c8c43d7a79f9de55822b66a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a30d2a466192a0051a32f1e45db826198d03733037408c92f100d9fc808db50"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81eb62c0700fb654fc5668a580d411cc8e24f1267e5e356d399fa316e0c184c3"
    sha256 cellar: :any,                 arm64_linux:       "4c0f62136c589ad5584a0d5c0cbee4ae9f1d607895e228d06b6ce568adf9ea10"
    sha256 cellar: :any,                 x86_64_linux:      "afd7f003fb7f4a07b624cb3bd71a9a6179d1db2fce9ca5865ef9fbd845b29976"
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
