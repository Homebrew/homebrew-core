class VespaCli < Formula
  desc "Command-line tool for Vespa.ai"
  homepage "https://vespa.ai"
  url "https://github.com/vespa-engine/vespa/archive/refs/tags/v8.804.15.tar.gz"
  sha256 "385c4b3b677b2a1b0910e29757563f14ecdd9b837635a0188bedbdbd4e889bf6"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/\D*?(\d+(?:\.\d+)+)(?:-\d+)?/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "425f8d77203c861c107a353fa1e467f1fd917c4878f70a264a47afaa42376424"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5dd1864b0312ac1261a060ce4caa068373ebd33dab6141fd27853ddc04509ea9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d17f1560557f428762fb3d5707e0d67861ab205eb7eddeccd292b6a017116aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "055643f3d0c93cb58a43ee3f3e8f7ae281f82a1df2beb47598ef94797e9158de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0f8b450ba42040f1760a181ef3682a647c76c4af528ce6ea488616a3625d850"
    sha256 cellar: :any,                 x86_64_linux:      "3cc2df1d2a99bd15e688827490b93d23f1cf55726a88e7c18d7edacdc50f8f74"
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
        # The Makefile pins `GOTOOLCHAIN` to the `go.mod` toolchain, which would be downloaded
        system "make", "install", "manpages", "GOTOOLCHAIN=local"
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
