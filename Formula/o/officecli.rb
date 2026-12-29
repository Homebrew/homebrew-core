class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.168.tar.gz"
  sha256 "3269fbdc3c19298bb3b01f74af6a1ceefb76fd76c85c516508c9d9ee01eef6ac"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9d0cb6c150b3ae179698a19cdbb47491785a32057810423cfff0a17ab98adec3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a669202947f906a4c99ffdbd49544c6593fa4bdb178436d59c59ee5aee146f3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "def8795b0dd80f3c64c0ade3c75493a4f2ba440df2684c9bfdc2038b4ab94b57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f52d14d6d9c8c32fb8f1dc97209ab6e7c7fb2b6ffaea3d6825cb316f9e32bcb2"
    sha256 cellar: :any,                 arm64_linux:       "f33a5d8760902c4d2a94274a8363745d2737208b696fba6c3d140bc2fb0bd526"
    sha256 cellar: :any,                 x86_64_linux:      "900d38fe58f1450bb0599233a300eb3415234b67ca697df3509c7024969dffbd"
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
