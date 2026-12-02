class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.3.tar.gz"
  sha256 "28feffd3b7b93dfbc693a1ff0de1194faaf1323b5e4d158eda69810445ca3a43"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "da3b6edde5c68af552efb4a85405270024f100fbf5289c5118c7db5ba87c27d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7fb83d6f425df33b358870d3ca7cb8a34bd5d6b7513678fb36a30b9ccedc1202"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2929550f4151cbfca971654780dc889a24c51b851aef63309c07fa0a1ce200a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9190e32ba3d6deae3cf514e50e6fe42cfd19c6358ffda0abee9cca9acdaed217"
    sha256 cellar: :any,                 arm64_linux:       "a5d3babd2f3fc4f970e1ae47b8c41eda9ed83d5a76787202ae15ac8eb39817b0"
    sha256 cellar: :any,                 x86_64_linux:      "65e1107d7f54c55aa1a85fdcf21cec6a7457529e8edcc1f324ae39c2a31f5849"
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
