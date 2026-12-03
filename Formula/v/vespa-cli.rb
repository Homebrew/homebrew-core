class VespaCli < Formula
  desc "Command-line tool for Vespa.ai"
  homepage "https://vespa.ai"
  url "https://github.com/vespa-engine/vespa/archive/refs/tags/v8.796.11.tar.gz"
  sha256 "719b6a7cb7a20c337fbad87ae732ce231c1584f004d5b3bb219c91304012481a"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/\D*?(\d+(?:\.\d+)+)(?:-\d+)?/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "57bdec2eb19042ebd08b54252c47abe3661fe1ca0fc78e18f42ae977b63e6de4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "109c9fba30cce9ea164d1c8bdc74e69ca8a5e4e0ebda672d3d15368b92d67638"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a17861a107b3d6ecd27c9f79dc095202fc7cdbe58be8da8d7193904f1758677"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68595320b0e973220b4da646409c450b562cb09042bbebe23a0e6770f9838c85"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9799640fb2b32169227b9173f67fd75e331b6c6346b02d045569c2b7d099e275"
    sha256 cellar: :any,                 x86_64_linux:      "51a80dcb3e74a41743ed6567146d187ba1e78ae296c6453b24889db4278d2dfa"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    cd "client/go" do
      system "go", "mod", "download"
    end
  end

  def install
    cd "client/go" do
      with_env(VERSION: version.to_s, PREFIX: prefix.to_s) do
        system "make", "install", "manpages"
      end
      generate_completions_from_executable(bin/"vespa", shell_parameter_format: :cobra)
    end
  end

  test do
    ENV["VESPA_CLI_HOME"] = testpath
    assert_match "Vespa CLI version #{version}", shell_output("#{bin}/vespa version")
    doc_id = "id:mynamespace:music::a-head-full-of-dreams"
    output = shell_output("#{bin}/vespa document get #{doc_id} 2>&1", 1)
    assert_match "Error: deployment not converged", output
    system bin/"vespa", "config", "set", "target", "cloud"
    assert_match "target = cloud", shell_output("#{bin}/vespa config get target")
  end
end
