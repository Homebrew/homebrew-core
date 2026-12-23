class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.625.tar.gz"
  sha256 "006a4576ebbe278fc2e145d1915a65572d152671328a760fc3a566ae376336c8"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "13ecb8329611216599360cb74b05c7408ea7a5e19ae9baec1d6319bf5ed04b4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1b9ae1f1cdb53209be30af5d1269851f04deafcd3e87861ba566b0ae0521f33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1b9ae1f1cdb53209be30af5d1269851f04deafcd3e87861ba566b0ae0521f33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1b9ae1f1cdb53209be30af5d1269851f04deafcd3e87861ba566b0ae0521f33"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6040834b04f5464ca1c2e7d47c697de9cfd8a9d52148ffbf210f85f5fce74a0f"
    sha256 cellar: :any,                 x86_64_linux:      "6b2c0d8810b1a8694c56f4e8d13b22d865e3c363044d7f83f2dd2c435ad19baf"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/fabric"
    # Install completions
    bash_completion.install "completions/fabric.bash" => "fabric-ai"
    fish_completion.install "completions/fabric.fish" => "fabric-ai.fish"
    zsh_completion.install "completions/_fabric" => "_fabric-ai"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fabric-ai --version")

    (testpath/".config/fabric/.env").write("t\n")
    output = pipe_output("#{bin}/fabric-ai --dry-run 2>&1", "", 1)
    assert_match "error loading .env file: unexpected character", output
  end
end
