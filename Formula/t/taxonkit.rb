class Taxonkit < Formula
  desc "NCBI taxonomy toolkit"
  homepage "https://bioinf.shenwei.me/taxonkit/"
  url "https://github.com/shenwei356/taxonkit/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "eb5a6641264f84997eaa22df7c9cad735c100b434dfd62c2560aba78164f34f6"
  license "MIT"
  head "https://github.com/shenwei356/taxonkit.git", branch: "master"

  bottle do
    manifest_sha256 "ba1f99b6890fbc08037f0e0b9b6889ff0b81508811c126575c4b69b44a142115"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e252a784779cd999bc5bcbc2ca96c78512159531a41d5ce952958d0939eafb2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e252a784779cd999bc5bcbc2ca96c78512159531a41d5ce952958d0939eafb2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e252a784779cd999bc5bcbc2ca96c78512159531a41d5ce952958d0939eafb2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f002347211d12db3d5b69bfc17b86494012b52c83cabbb572deba2fb9250109"
    sha256 cellar: :any,                 x86_64_linux:      "7cb7cc4321cb96e79e9090ee14558d02acd970118abd64620b0a22de50907e30"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./taxonkit"

    # The completion command writes to a file instead of stdout
    %w[bash zsh fish].each do |shell|
      system bin/"taxonkit", "genautocomplete", "--shell", shell, "--file", "completion.#{shell}"
    end
    bash_completion.install "completion.bash" => "taxonkit"
    zsh_completion.install "completion.zsh" => "_taxonkit"
    fish_completion.install "completion.fish" => "taxonkit.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/taxonkit version")

    # A cut-down NCBI taxonomy dump: root, Bacteria, Proteobacteria, E. coli.
    (testpath/"nodes.dmp").write <<~EOS
      1\t|\t1\t|\tno rank\t|
      2\t|\t1\t|\tsuperkingdom\t|
      1224\t|\t2\t|\tphylum\t|
      562\t|\t1224\t|\tspecies\t|
    EOS
    (testpath/"names.dmp").write <<~EOS
      1\t|\troot\t|\t\t|\tscientific name\t|
      2\t|\tBacteria\t|\t\t|\tscientific name\t|
      1224\t|\tProteobacteria\t|\t\t|\tscientific name\t|
      562\t|\tEscherichia coli\t|\t\t|\tscientific name\t|
    EOS

    lineage = pipe_output("#{bin}/taxonkit lineage --data-dir #{testpath} 2>/dev/null", "562\n", 0)
    assert_equal "562\tBacteria;Proteobacteria;Escherichia coli", lineage.strip

    name = pipe_output("#{bin}/taxonkit name2taxid --data-dir #{testpath} 2>/dev/null", "Escherichia coli\n", 0)
    assert_match "562", name
  end
end
