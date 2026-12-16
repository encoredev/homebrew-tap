class EncoreNightly < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.1.0-nightly.20261216"
  checksums = {
    "aarch64-apple-darwin" => "3363db1aee0817f45fd6b2bb7357df15d457cc62e5d74e7e87014d2e629529a7",
    "x86_64-apple-darwin" => "badc69ae1a4a8cf6d8b85c5362e7f028b3047fcf56bbcf5a70180ce76fe81b83",
    "aarch64-unknown-linux-gnu" => "dd8e0a04a0e945e0e428a56eaf781c4ce0cb6bec024b89795453d4beccd4e06d",
    "x86_64-unknown-linux-gnu" => "0b9e1ddead6c03fd7e2fbc5cc8c61b8ee6f1c4b21b73c25cf8845c6834d11d16",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore-nightly"
    executable = bin/"encore-nightly"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore-nightly component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore-nightly --version")
  end
end
