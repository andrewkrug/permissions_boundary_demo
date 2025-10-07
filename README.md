# Lab: The AWS Permissions Boundary Guardrail

## Objective
To understand how an IAM Permissions Boundary acts as a "guardrail" or ceiling on the maximum permissions an IAM role can have, even when its primary permissions policy is overly permissive. This lab uses a CloudFormation template to ensure a consistent and repeatable setup.

## Scenario
You are a senior cloud administrator. You need to create a role for a junior developer. This developer needs to manage Amazon EC2 instances, but under no circumstances should they be able to create or modify IAM users or roles, which is a highly sensitive permission. You will deploy two roles via CloudFormation to see the difference a permissions boundary makes.

---

## Part 1: Deploying the Lab Environment

You will use the provided `permissions-boundary-lab.yaml` file to create all the necessary resources. You can do this through the AWS Console, AWS CLI, or using the provided Makefile.

### Option A: Deploy via Makefile (Recommended)
1.  Open your terminal and ensure your AWS CLI is configured.
2.  Navigate to the project directory.
3.  Run the following command:
    ```bash
    make deploy
    ```
4.  The Makefile will create the stack and wait for completion automatically.

### Option B: Deploy via AWS Console
1.  Navigate to the **CloudFormation** service in the AWS Console.
2.  Click **Create stack** and choose **With new resources (standard)**.
3.  Select **Upload a template file**, choose the `permissions-boundary-lab.yaml` file, and click **Next**.
4.  Enter a **Stack name**, such as `PermissionsLab`, and click **Next**.
5.  On the review page, scroll to the bottom and check the box that says **"I acknowledge that AWS CloudFormation might create IAM resources."**
6.  Click **Create stack**.
7.  Wait for the stack status to change to **CREATE_COMPLETE**. You are now ready for testing.

### Option C: Deploy via AWS CLI
1.  Open your terminal and ensure your AWS CLI is configured.
2.  Navigate to the directory where you saved `permissions-boundary-lab.yaml`.
3.  Run the following command:
    ```bash
    aws cloudformation create-stack \
      --stack-name PermissionsLab \
      --template-body file://permissions-boundary-lab.yaml \
      --capabilities CAPABILITY_NAMED_IAM
    ```
4.  Wait for the stack creation to complete before proceeding.

### Check Deployment Status
To check the status of your stack at any time:
```bash
make status
```

---

## Part 2: Testing the Permissions

Now you'll assume each role and attempt to perform two actions: one that should be allowed (launching an EC2 instance) and one that should be blocked (creating an IAM user).

### Test 1: The Unrestricted Role 🚨
1.  In the top-right corner of the AWS Console, click on your username and select **Switch role**.
2.  Enter your Account ID and the role name `Junior-Dev-Unrestricted-CFN`. Use a display name like "Unrestricted Role" and click **Switch role**.
3.  **Attempt EC2 Action:** Navigate to the **EC2** service and try to launch a `t2.micro` instance.
    * **Expected Result:** **SUCCESS**. The `Broad-Admin-Policy-CFN` allows this.
4.  **Attempt IAM Action:** Navigate to the **IAM** service and try to create a new user named `test-user`.
    * **Expected Result:** **SUCCESS**. The `Broad-Admin-Policy-CFN` also allows this. **This demonstrates the security risk!**
5.  After testing, switch back to your original user. **Be sure to terminate the EC2 instance and delete the `test-user` you created.**

### Test 2: The Restricted Role 🔒
1.  Once again, click your username and select **Switch role**.
2.  This time, use the role name `Junior-Dev-Restricted-CFN`. Use a display name like "Restricted Role" and click **Switch role**.
3.  **Attempt EC2 Action:** Navigate to the **EC2** service and try to launch a `t2.micro` instance.
    * **Expected Result:** **SUCCESS**. The action is allowed by *both* the permissions policy and the permissions boundary.
4.  **Attempt IAM Action:** Navigate to the **IAM** service and try to create a new user.
    * **Expected Result:** **FAILURE**. You will receive an "Access Denied" error because the permissions boundary does not allow IAM actions.

---

## Part 3: Cleanup

To avoid any future costs or security issues, you must delete the CloudFormation stack. This will automatically remove all the roles and policies it created.

### Option A: Cleanup via Makefile (Recommended)
1.  Run the following command in your terminal:
    ```bash
    make delete
    ```
    This will delete the stack and wait for the deletion to complete.

### Option B: Console Cleanup
1.  Navigate to the **CloudFormation** service.
2.  Select the stack you created (e.g., `PermissionsLab`).
3.  Click **Delete**.

### Option C: CLI Cleanup
1.  Run the following command in your terminal:
    ```bash
    aws cloudformation delete-stack --stack-name PermissionsLab
    ```
