#include <assert.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

typedef struct TreeeeNode {
  size_t l_idx, r_idx;
  int val;
  struct TreeeeNode *left, *right;
} TreeeeNode;

TreeeeNode* create_node(int val, size_t l, size_t r) {
  TreeeeNode* new_node = (TreeeeNode*)malloc(sizeof(TreeeeNode));
  new_node->l_idx = l;
  new_node->r_idx = r;
  new_node->val = val;
  new_node->left = NULL;
  new_node->right = NULL;
  return new_node;
}

typedef struct NumArray {
  TreeeeNode* root;
} NumArray;

TreeeeNode* make_tree(int* nums, const size_t l, const size_t r) {
  if (l == r) return create_node(nums[l], l, r);
  // printf("here\n");
  size_t m = l + (r - l) / 2;
  TreeeeNode* node = create_node(0, l, r);
  node->left = make_tree(nums, l, m);
  // if (node->left)
  node->val += node->left->val;
  node->right = make_tree(nums, m + 1, r);
  // if (node->right)
  node->val += node->right->val;

  return node;
}

void inorder(TreeeeNode* root) {
  if (!root) return;
  inorder(root->left);
  printf("curr = %d, l = %lu, r = %lu\n", root->val, root->l_idx, root->r_idx);
  inorder(root->right);
}
NumArray* numArrayCreate(int* nums, int numsSize) {
  NumArray* n_array = (NumArray*)malloc(sizeof(NumArray));
  n_array->root = make_tree(nums, 0, numsSize - 1);
  inorder(n_array->root);
  return n_array;
}

int tree_update(TreeeeNode* node, size_t idx, int val) {
  if (!node) return 0;
  int prev_val = node->val;
  if (node->l_idx == node->r_idx) {
    node->val = val;
    return val - prev_val;
  }
  size_t m = node->l_idx + (node->r_idx - node->l_idx) / 2;
  if (m >= idx) {
    node->val += tree_update(node->left, idx, val);
  } else {
    node->val += tree_update(node->right, idx, val);
  }
  return node->val - prev_val;
}
void numArrayUpdate(NumArray* obj, int index, int val) { tree_update(obj->root, index, val); }

int find_sum_range(TreeeeNode* node, size_t l, size_t r) {
  // printf("l_idx=%d, r_idx=%d, l=%d, r=%d -> cond=%d\n", node->l_idx,
  //        node->r_idx, l, r, (node->l_idx < r || node->r_idx > l));
  if (!node || node->l_idx > r || node->r_idx < l) return 0;
  if (l <= node->l_idx && node->r_idx <= r) return node->val;

  return find_sum_range(node->left, l, r) + find_sum_range(node->right, l, r);
}
int numArraySumRange(NumArray* obj, int left, int right) {
  assert(left >= 0);
  assert(right >= 0);
  int sum = find_sum_range(obj->root, left, right);
  printf("sum = %d\n", sum);
  return sum;
}

void free_tree(TreeeeNode* root) {
  if (!root) return;
  free_tree(root->left);
  free_tree(root->right);
  free(root);
}
void numArrayFree(NumArray* obj) {
  if (!obj) return;
  free_tree(obj->root);
  free(obj);
}

int main(void) {
  // Test 1: Basic construction and range queries
  int nums1[] = {1, 3, 5};
  NumArray* arr1 = numArrayCreate(nums1, 3);

  assert(numArraySumRange(arr1, 0, 2) == 9);
  assert(numArraySumRange(arr1, 0, 0) == 1);
  assert(numArraySumRange(arr1, 1, 1) == 3);
  assert(numArraySumRange(arr1, 2, 2) == 5);
  assert(numArraySumRange(arr1, 0, 1) == 4);
  assert(numArraySumRange(arr1, 1, 2) == 8);

  // Test 2: Update first element
  numArrayUpdate(arr1, 0, 10);

  assert(numArraySumRange(arr1, 0, 2) == 18);
  assert(numArraySumRange(arr1, 0, 0) == 10);
  assert(numArraySumRange(arr1, 1, 2) == 8);

  // Test 3: Update middle element
  numArrayUpdate(arr1, 1, 7);

  assert(numArraySumRange(arr1, 0, 2) == 22);
  assert(numArraySumRange(arr1, 0, 1) == 17);
  assert(numArraySumRange(arr1, 1, 1) == 7);

  // Test 4: Update last element
  numArrayUpdate(arr1, 2, -5);

  assert(numArraySumRange(arr1, 0, 2) == 12);
  assert(numArraySumRange(arr1, 1, 2) == 2);

  // Test 5: Update to the same value
  numArrayUpdate(arr1, 1, 7);

  assert(numArraySumRange(arr1, 0, 2) == 12);

  // Test 6: Multiple updates to the same index
  numArrayUpdate(arr1, 0, 20);
  numArrayUpdate(arr1, 0, 30);

  assert(numArraySumRange(arr1, 0, 0) == 30);
  assert(numArraySumRange(arr1, 0, 2) == 32);

  numArrayFree(arr1);

  // Test 7: Single-element array
  int nums2[] = {42};
  NumArray* arr2 = numArrayCreate(nums2, 1);

  assert(numArraySumRange(arr2, 0, 0) == 42);

  numArrayUpdate(arr2, 0, 100);

  assert(numArraySumRange(arr2, 0, 0) == 100);

  numArrayUpdate(arr2, 0, -10);

  assert(numArraySumRange(arr2, 0, 0) == -10);

  numArrayFree(arr2);

  // Test 8: Larger array with negative values
  int nums3[] = {-2, 0, 3, -5, 2, -1};
  NumArray* arr3 = numArrayCreate(nums3, 6);

  assert(numArraySumRange(arr3, 0, 5) == -3);
  assert(numArraySumRange(arr3, 0, 2) == 1);
  assert(numArraySumRange(arr3, 2, 5) == -1);
  assert(numArraySumRange(arr3, 3, 4) == -3);

  numArrayUpdate(arr3, 3, 10);

  assert(numArraySumRange(arr3, 0, 5) == 12);
  assert(numArraySumRange(arr3, 3, 4) == 12);

  numArrayFree(arr3);

  // Test 9: Non-power-of-two array size
  int nums4[] = {1, 2, 3, 4, 5, 6, 7};
  NumArray* arr4 = numArrayCreate(nums4, 7);

  assert(numArraySumRange(arr4, 0, 6) == 28);
  assert(numArraySumRange(arr4, 2, 5) == 18);
  assert(numArraySumRange(arr4, 4, 6) == 18);

  numArrayUpdate(arr4, 6, 100);

  assert(numArraySumRange(arr4, 0, 6) == 121);
  assert(numArraySumRange(arr4, 4, 6) == 111);

  numArrayFree(arr4);

  printf("tests passed\n");

  return 0;
}
