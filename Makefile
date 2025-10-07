.PHONY: deploy delete status help

STACK_NAME ?= PermissionsLab
TEMPLATE_FILE = permissions-boundary-lab.yaml

help:
	@echo "Available targets:"
	@echo "  make deploy   - Deploy the CloudFormation stack"
	@echo "  make delete   - Delete the CloudFormation stack"
	@echo "  make status   - Check the status of the stack"
	@echo ""
	@echo "Options:"
	@echo "  STACK_NAME    - Name of the CloudFormation stack (default: PermissionsLab)"

deploy:
	@echo "Deploying CloudFormation stack: $(STACK_NAME)..."
	aws cloudformation create-stack \
		--stack-name $(STACK_NAME) \
		--template-body file://$(TEMPLATE_FILE) \
		--capabilities CAPABILITY_NAMED_IAM
	@echo "Waiting for stack creation to complete..."
	aws cloudformation wait stack-create-complete --stack-name $(STACK_NAME)
	@echo "Stack deployed successfully!"

delete:
	@echo "Deleting CloudFormation stack: $(STACK_NAME)..."
	aws cloudformation delete-stack --stack-name $(STACK_NAME)
	@echo "Waiting for stack deletion to complete..."
	aws cloudformation wait stack-delete-complete --stack-name $(STACK_NAME)
	@echo "Stack deleted successfully!"

status:
	@aws cloudformation describe-stacks \
		--stack-name $(STACK_NAME) \
		--query 'Stacks[0].[StackName,StackStatus]' \
		--output table 2>/dev/null || echo "Stack $(STACK_NAME) does not exist"
