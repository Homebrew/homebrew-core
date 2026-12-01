class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "5ca12fe6d0a4797406e5b2e97d2478002e269364e296905bdd4b53765cd50ff9"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "f241776598b3c3efbabf9fe058d242d06154281f86167fc2da0749dc1c0cd562"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5fe098301b5ead544d0e79801174062320b56d232dd2206b36920c28eaef6f6f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "820302bb8700bee559478c3e1f48e2690fe348ef83886e23b5479e47532ec32c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47d149c41a120cf5873864ebdde41dd8db637e28620e37512036903d6caaeadc"
    sha256 cellar: :any,                 arm64_linux:       "565e4781d4ba6a605093b0321d676027f08f7c919b3d63ce4bb2ffea7178972a"
    sha256 cellar: :any,                 x86_64_linux:      "3239bbb56e83eb50f6c8e59e8afe97459aa0ee1e31464741081669761f3f7956"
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
