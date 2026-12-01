class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.2.tar.gz"
  sha256 "df201b090ab7d228a0fe5a515e109665e1d8c5a5864c6279e22ac54ee5cfd039"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "1166408be1bb772add2e59ebe7082ed07fd6d9d0f129100745ee9e7aa23cf31a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "591eda22081f83a4910f73f00c1f614bb5e5e0299c0fe2496e5225c2405855d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "595cf6a8944dc1f9fa1cd8769ec2c2608a711ea6ae6feb4e383de71399f2b915"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5e10411397b6cca53afeeb28829c77acc6fbf18e32010d724a8b0026e08d59d"
    sha256 cellar: :any,                 arm64_linux:       "fc9b7a57f8fc74d57c3d5a5bc4329fcdc216cade194d95bf41dd071c33c61038"
    sha256 cellar: :any,                 x86_64_linux:      "59b2dbaba6f4728c3af1b3dcf54a1b4e1a61a9b6338259f97074e48f79844181"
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
