<script lang="ts">
  import { authClient } from '$lib/auth-client';

  let name = $state('');
  let email = $state('');
  let password = $state('');
  let errorMessage = $state('');
  let confirmationMessage = $state('');
  let isSubmitting = $state(false);

  async function submit(event: SubmitEvent) {
    event.preventDefault();
    errorMessage = '';
    confirmationMessage = '';
    isSubmitting = true;

    try {
      const result = await authClient.signUp.email({
        name: name.trim(),
        email: email.trim(),
        password,
        callbackURL: '/verified'
      });

      if (result.error) {
        console.error('Signup returned an error: ', result.error);
        errorMessage = 'Unable to create account.';
        return;
      }

      confirmationMessage =
        'If an account can be created for this address, we’ll send a verification link. Check your inbox and spam folder.';
    } catch (error) {
      console.error('Unexpected error during signup: ', error);
      errorMessage = 'Registration is unavailable. Please try again.';
    } finally {
      isSubmitting = false;
    }
  }
</script>

<svelte:head>
  <title>Create account | Library of Things</title>
  <meta name="description" content="Create a Library of Things account." />
</svelte:head>

<main class="auth-layout">
  <section class="auth-panel" aria-labelledby="register-title">
    <a class="back-link" href="/">Library of Things</a>
    <h1 id="register-title">Create an account</h1>
    <p>Enter your details to get started. You’ll need to verify your email address before signing in. Please use a password manager to create and store your password.</p>

    <form onsubmit={submit}>
      <label for="name">Name</label>
      <input
        id="name"
        name="name"
        type="text"
        autocomplete="name"
        required
        bind:value={name}
      />

      <label for="email">Email address</label>
      <input
        id="email"
        name="email"
        type="email"
        autocomplete="email"
        required
        bind:value={email}
      />

      <label for="password">Password</label>
      <input
        id="password"
        name="password"
        type="password"
        autocomplete="new-password"
        minlength="8"
        maxlength="128"
        required
        bind:value={password}
      />
      <p>Password must be at least 8 characters long.</p>

      {#if errorMessage}
        <p class="form-error" role="alert">{errorMessage}</p>
      {/if}

      {#if confirmationMessage}
        <p role="status">{confirmationMessage}</p>
      {/if}

      <button type="submit" disabled={isSubmitting}>
        {isSubmitting ? 'Creating account…' : 'Create account'}
      </button>
    </form>

    <p>Already have an account? <a href="/login">Sign in</a>.</p>
  </section>
</main>
