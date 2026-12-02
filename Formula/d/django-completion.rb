class DjangoCompletion < Formula
  desc "Bash completion for Django"
  homepage "https://www.djangoproject.com/"
  url "https://github.com/django/django/archive/refs/tags/6.1.4.tar.gz"
  sha256 "6c855bd60b9a28d7d30110ec60331f17e8630a697fe2392a824b7a28f7976c5c"
  license "BSD-3-Clause"
  head "https://github.com/django/django.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5cbd354d88eb3500c0aa024b6339aa017f9823c182acc73260b61e6ce342fc8b"
    sha256 cellar: :any_skip_relocation, all: "a83483c003690d7a8f338162d130df80e92e2013f0b80486cebf863022e6f5a4"
  end

  deny_network_access!

  def install
    bash_completion.install "extras/django_bash_completion" => "django"
  end

  test do
    assert_match "-F _django_completion",
      shell_output("bash -c 'source #{bash_completion}/django && complete -p django-admin'")
  end
end
