class LovableOj < Formula
  desc "Experimental next generation frontend tooling"
  homepage "https://github.com/lovablelabs/oj"
  url "https://github.com/lovablelabs/oj/archive/refs/tags/v0.5.14.tar.gz"
  sha256 "c28712f91b1304e1ed0398c2e365d53459c6277b33d582f39f5f83647e77f2af"
  license "MIT"
  head "https://github.com/lovablelabs/oj.git", branch: "main"

  bottle do
    manifest_sha256 "49f8a2883efd4625f4de8e5a7dd212a107e141c0a235c939250ce0217deba93d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4bf28fdcac0f0f065e3fc0fcda7c4f4a9708e3ccb1b68d69508056cf6181532f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57b0b48cdc6891800e7d267956e076fb2375de8babfd8797a7da604f5163ef7a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75b0387a0ab4d164d71a684b1de723b1007fc4e3cc0ddebc4e18017ddf8a1e13"
    sha256 cellar: :any,                 arm64_linux:       "5ddd2c81a4a6cf531a21d86e5d4122cedf7e909cbc17a9c4293a46e48f971f11"
    sha256 cellar: :any,                 x86_64_linux:      "afda96a1ae34574a12f36c544c552771abe645038629ef62218c4dbae438dc74"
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
