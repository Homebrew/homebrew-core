class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.21.tar.gz"
  sha256 "7f047b12900cb53cd44f0a3fc5e80b1bcf73947d213d0a612e4b5a6e0b25931b"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "b0899b29774ca54cb7d00afe2330ac00a4790afdc23cb6843f72335b370c5ef8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fc20c9775f9c75e4c906ec700efe487872081828ef2d981e729d06809fa6aac8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3dd6eff1ba8b7b53124d5fadaacc9933ec3fc1a88dbe852f77afa6b46d79a9fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02ef1eea9d4898465adca2b05217a91aaec0d40b95ec1d3fd30fed3ba36d33bb"
    sha256 cellar: :any,                 arm64_linux:       "bce7af45779dddf7a7ac9b3688efbd62f2beaeb234cd0d56d3b87b1942dd0fd3"
    sha256 cellar: :any,                 x86_64_linux:      "739d734ae18eeaa2bd2740f05be3285aff20834d5e8a6514c99b0c28f5665c7a"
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
