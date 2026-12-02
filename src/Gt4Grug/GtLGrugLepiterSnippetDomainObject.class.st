Class {
	#name : 'GtLGrugLepiterSnippetDomainObject',
	#superclass : 'Object',
	#instVars : [
		'snippetUid',
		'snippet'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugLepiterSnippetDomainObject >> snippet [
	^ snippet
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetDomainObject >> snippet: anObject [
	snippet := anObject
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetDomainObject >> snippetUid [
	^ snippetUid
]

{ #category : 'accessing' }
GtLGrugLepiterSnippetDomainObject >> snippetUid: anObject [
	snippetUid := anObject
]

{ #category : 'as yet unclassified' }
GtLGrugLepiterSnippetDomainObject >> snippetUidDescription [
	<magritteDescription>

	^ MAStringDescription new
		label: 'Snippet uid';
		accessor: #snippetUid;
		beRequired
]
