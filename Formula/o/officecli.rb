class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.164.tar.gz"
  sha256 "1865dd271413e0416ce66edd1c5fcff20362e529541369b9cc9ab2df47663028"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d73f5054887fc0ab9c813e2e8f2ba253a360a44905b5e85dc3486edc3a1be7d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b86ddbdbb75d27092dd755a855c12293a6fb4486ecebdf6ff54fc95389f4d8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ee553d6b9fe488b82b9c611550b163a0919a3db1699fc831b3067b90892f2af1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4db5dcfe3a942bc0ffbd2b8b9d16b5c1919e0ee70144d859bf6ab4bb2a5cd79"
    sha256 cellar: :any,                 arm64_linux:       "177490509bfa967b13f413eb483b35a02924138235c08f099fc2a08c15afc231"
    sha256 cellar: :any,                 x86_64_linux:      "86f01433e4777e32c8455af0a16224de6291cc4e68ef9f398ed5073c20ab736a"
  end

  depends_on "dotnet@10"

  deny_network_access!

  def fetch
    system "dotnet", "restore", "src/officecli/officecli.csproj", "--use-current-runtime"
  end

  def install
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = Formula["dotnet@10"]
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-restore
      --no-self-contained
      --use-current-runtime
      -p:PublishTrimmed=false
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "src/officecli/officecli.csproj", *args
    bin.install_symlink libexec/"officecli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/officecli --version")
    system bin/"officecli", "create", "test.docx"
    assert_path_exists testpath/"test.docx"
    system bin/"officecli", "add", "test.docx", "/body", "--type", "paragraph", "--prop", "text=Hello from Homebrew"
    output = shell_output("#{bin}/officecli view test.docx text --json")
    assert_match "Hello from Homebrew", output
  end
end
